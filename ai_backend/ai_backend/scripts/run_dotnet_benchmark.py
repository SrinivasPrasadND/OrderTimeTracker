import argparse
import json
import re
import statistics
from datetime import datetime, timezone
from pathlib import Path

import httpx


def utc_now_iso() -> str:
    return datetime.now(timezone.utc).isoformat()


def load_queries(path: Path) -> list[str]:
    data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, list) or not all(isinstance(x, str) and x.strip() for x in data):
        raise ValueError("Query file must be a JSON array of non-empty strings.")
    return [q.strip() for q in data]


def normalize_sql(sql: str) -> str:
    return re.sub(r"\s+", " ", (sql or "").strip()).lower()


def parse_jsonl(path: Path) -> list[dict]:
    if not path.exists():
        return []

    rows: list[dict] = []
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line:
            continue
        try:
            rows.append(json.loads(line))
        except json.JSONDecodeError:
            continue
    return rows


def pick_latest_by_question(records: list[dict]) -> dict[str, dict]:
    latest: dict[str, dict] = {}
    for rec in records:
        q = rec.get("question")
        ts = rec.get("timestamp_utc", "")
        if not isinstance(q, str):
            continue
        if q not in latest:
            latest[q] = rec
            continue
        if str(latest[q].get("timestamp_utc", "")) <= str(ts):
            latest[q] = rec
    return latest


def dotnet_login(
    client: httpx.Client,
    base_url: str,
    email: str,
    password: str,
) -> str:
    resp = client.post(
        f"{base_url.rstrip('/')}/api/auth/login",
        json={"email": email, "password": password},
    )
    resp.raise_for_status()
    body = resp.json()
    token = body.get("token") or body.get("Token")
    if not token:
        raise RuntimeError("Login succeeded but token was missing in response.")
    return token


def run_dotnet_queries(
    client: httpx.Client,
    base_url: str,
    token: str,
    queries: list[str],
) -> tuple[list[dict], dict]:
    headers = {"Authorization": f"Bearer {token}"}
    records: list[dict] = []

    for index, q in enumerate(queries, start=1):
        print(f"[{index}/{len(queries)}] {q}", flush=True)
        started = datetime.now(timezone.utc)
        record = {
            "timestamp_utc": utc_now_iso(),
            "source": "dotnet_proxy",
            "success": False,
            "question": q,
            "http_status": 0,
            "execution_ms": None,
            "client_roundtrip_ms": None,
            "row_count": 0,
            "columns": [],
            "rows": [],
            "sql": "",
            "natural_language_response": "",
            "error": "",
        }

        try:
            resp = client.post(
                f"{base_url.rstrip('/')}/api/ai/query",
                headers=headers,
                json={"question": q, "context": {"source": "dotnet-benchmark"}},
            )
            elapsed_ms = int((datetime.now(timezone.utc) - started).total_seconds() * 1000)
            record["client_roundtrip_ms"] = elapsed_ms
            record["http_status"] = resp.status_code

            if resp.status_code == 200:
                body = resp.json()
                record["success"] = True
                record["execution_ms"] = body.get("execution_ms")
                record["row_count"] = body.get("row_count", 0)
                record["columns"] = body.get("columns", [])
                record["rows"] = body.get("rows", [])
                record["sql"] = body.get("sql", "")
                record["natural_language_response"] = body.get("natural_language_response", "")
            else:
                try:
                    err_body = resp.json()
                    record["error"] = err_body.get("message") or err_body.get("detail") or json.dumps(err_body)
                except Exception:
                    record["error"] = resp.text
        except Exception as exc:
            elapsed_ms = int((datetime.now(timezone.utc) - started).total_seconds() * 1000)
            record["client_roundtrip_ms"] = elapsed_ms
            record["error"] = str(exc)

        records.append(record)
        print(
            f"    status={record['http_status']} success={record['success']} roundtrip_ms={record['client_roundtrip_ms']}",
            flush=True,
        )

    exec_values = [r["execution_ms"] for r in records if isinstance(r.get("execution_ms"), int)]
    rt_values = [r["client_roundtrip_ms"] for r in records if isinstance(r.get("client_roundtrip_ms"), int)]
    success_count = sum(1 for r in records if r["success"])

    summary = {
        "timestamp_utc": utc_now_iso(),
        "total_queries": len(records),
        "success_count": success_count,
        "fail_count": len(records) - success_count,
        "success_rate": round((success_count / len(records)) * 100, 2) if records else 0.0,
        "avg_execution_ms": round(statistics.mean(exec_values), 2) if exec_values else None,
        "avg_roundtrip_ms": round(statistics.mean(rt_values), 2) if rt_values else None,
    }
    return records, summary


def compare_with_direct_logs(dotnet_records: list[dict], direct_log_path: Path) -> dict:
    direct_records = parse_jsonl(direct_log_path)
    latest_direct = pick_latest_by_question(direct_records)

    per_question: list[dict] = []
    matched = 0
    missing_in_direct = 0
    row_count_match = 0
    rows_match = 0
    sql_match = 0

    for d in dotnet_records:
        q = d["question"]
        baseline = latest_direct.get(q)
        if not baseline:
            missing_in_direct += 1
            per_question.append(
                {
                    "question": q,
                    "has_direct_baseline": False,
                    "dotnet_success": d.get("success"),
                    "direct_success": None,
                    "row_count_match": None,
                    "rows_match": None,
                    "sql_match": None,
                    "execution_ms_dotnet": d.get("execution_ms"),
                    "execution_ms_direct": None,
                    "execution_ms_delta": None,
                }
            )
            continue

        matched += 1
        direct_row_count = baseline.get("row_count")
        direct_rows = baseline.get("rows")
        direct_sql = baseline.get("sql", "")

        is_row_count_match = d.get("row_count") == direct_row_count
        is_rows_match = d.get("rows") == direct_rows
        is_sql_match = normalize_sql(d.get("sql", "")) == normalize_sql(direct_sql)

        if is_row_count_match:
            row_count_match += 1
        if is_rows_match:
            rows_match += 1
        if is_sql_match:
            sql_match += 1

        dotnet_exec = d.get("execution_ms")
        direct_exec = baseline.get("execution_ms")
        exec_delta = None
        if isinstance(dotnet_exec, int) and isinstance(direct_exec, int):
            exec_delta = dotnet_exec - direct_exec

        per_question.append(
            {
                "question": q,
                "has_direct_baseline": True,
                "dotnet_success": d.get("success"),
                "direct_success": baseline.get("success"),
                "row_count_match": is_row_count_match,
                "rows_match": is_rows_match,
                "sql_match": is_sql_match,
                "execution_ms_dotnet": dotnet_exec,
                "execution_ms_direct": direct_exec,
                "execution_ms_delta": exec_delta,
            }
        )

    return {
        "timestamp_utc": utc_now_iso(),
        "direct_log_path": str(direct_log_path),
        "dotnet_queries": len(dotnet_records),
        "matched_questions": matched,
        "missing_in_direct": missing_in_direct,
        "row_count_match_count": row_count_match,
        "rows_match_count": rows_match,
        "sql_match_count": sql_match,
        "per_question": per_question,
    }


def write_jsonl(path: Path, records: list[dict]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8") as f:
        for rec in records:
            f.write(json.dumps(rec, ensure_ascii=False) + "\n")


def write_json(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=False), encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Run benchmark queries through .NET /api/ai/query, log JSONL, and compare with direct ai_backend query logs."
    )
    parser.add_argument("--base-url", default="https://localhost:7050", help=".NET API base URL")
    parser.add_argument("--email", required=True, help="Login email for .NET API")
    parser.add_argument("--password", required=True, help="Login password for .NET API")
    parser.add_argument(
        "--queries-file",
        default=str(Path(__file__).parent / "benchmark_queries.json"),
        help="Path to JSON file containing benchmark questions",
    )
    parser.add_argument(
        "--dotnet-log-file",
        default="",
        help="Optional explicit JSONL output path. Defaults to ai_backend/logs/query_runs_dotnet_<timestamp>.jsonl",
    )
    parser.add_argument(
        "--direct-log-file",
        default=str(Path(__file__).parent.parent / "logs" / "query_runs.jsonl"),
        help="Path to direct ai_backend query log JSONL for comparison",
    )
    parser.add_argument(
        "--comparison-file",
        default="",
        help="Optional explicit comparison JSON path. Defaults to ai_backend/logs/benchmarks/dotnet_vs_direct_<timestamp>.json",
    )
    parser.add_argument(
        "--timeout-sec",
        type=float,
        default=300.0,
        help="Request timeout in seconds",
    )
    parser.add_argument(
        "--insecure",
        action="store_true",
        help="Disable TLS certificate verification (useful for local dev certs)",
    )

    args = parser.parse_args()

    queries = load_queries(Path(args.queries_file))
    ts = datetime.now(timezone.utc).strftime("%Y%m%d_%H%M%S")

    dotnet_log_path = (
        Path(args.dotnet_log_file)
        if args.dotnet_log_file
        else Path(__file__).parent.parent / "logs" / f"query_runs_dotnet_{ts}.jsonl"
    )
    comparison_path = (
        Path(args.comparison_file)
        if args.comparison_file
        else Path(__file__).parent.parent / "logs" / "benchmarks" / f"dotnet_vs_direct_{ts}.json"
    )

    with httpx.Client(timeout=args.timeout_sec, verify=not args.insecure, follow_redirects=True) as client:
        token = dotnet_login(client, args.base_url, args.email, args.password)
        records, summary = run_dotnet_queries(client, args.base_url, token, queries)

    write_jsonl(dotnet_log_path, records)
    comparison = compare_with_direct_logs(records, Path(args.direct_log_file))

    combined = {
        "dotnet_run_summary": summary,
        "comparison_summary": {
            k: v for k, v in comparison.items() if k != "per_question"
        },
        "per_question": comparison["per_question"],
        "dotnet_log_file": str(dotnet_log_path),
    }
    write_json(comparison_path, combined)

    print(f"Total: {summary['total_queries']}")
    print(f"Success: {summary['success_count']}")
    print(f"Fail: {summary['fail_count']}")
    print(f"Success Rate: {summary['success_rate']}%")
    print(f"Avg backend execution (ms): {summary['avg_execution_ms']}")
    print(f"Avg roundtrip (ms): {summary['avg_roundtrip_ms']}")
    print(f"Dotnet Log: {dotnet_log_path}")
    print(f"Comparison: {comparison_path}")
    print(
        "Matched questions: "
        f"{comparison['matched_questions']}, "
        f"Row-count matches: {comparison['row_count_match_count']}, "
        f"Rows matches: {comparison['rows_match_count']}, "
        f"SQL matches: {comparison['sql_match_count']}"
    )


if __name__ == "__main__":
    main()
