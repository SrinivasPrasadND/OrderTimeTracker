import argparse
import csv
import json
import statistics
from datetime import datetime, timezone
from pathlib import Path

import httpx


def load_queries(path: Path) -> list[str]:
    data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, list) or not all(isinstance(x, str) and x.strip() for x in data):
        raise ValueError("Query file must be a JSON array of non-empty strings.")
    return [q.strip() for q in data]


def run_benchmark(api_url: str, api_key: str, queries: list[str], timeout_sec: float) -> dict:
    headers = {"X-Internal-API-Key": api_key}
    results: list[dict] = []

    with httpx.Client(timeout=timeout_sec) as client:
        for q in queries:
            payload = {"question": q}
            start = datetime.now(timezone.utc)
            try:
                response = client.post(api_url, headers=headers, json=payload)
                duration_ms = int((datetime.now(timezone.utc) - start).total_seconds() * 1000)

                if response.status_code == 200:
                    body = response.json()
                    results.append(
                        {
                            "question": q,
                            "success": True,
                            "http_status": 200,
                            "execution_ms": body.get("execution_ms", duration_ms),
                            "row_count": body.get("row_count", 0),
                            "sql": body.get("sql", ""),
                            "natural_language_response": body.get("natural_language_response", ""),
                            "error": "",
                        }
                    )
                else:
                    error_text = ""
                    try:
                        error_text = response.json().get("detail", "")
                    except Exception:
                        error_text = response.text
                    results.append(
                        {
                            "question": q,
                            "success": False,
                            "http_status": response.status_code,
                            "execution_ms": duration_ms,
                            "row_count": 0,
                            "sql": "",
                            "natural_language_response": "",
                            "error": error_text,
                        }
                    )
            except Exception as exc:
                duration_ms = int((datetime.now(timezone.utc) - start).total_seconds() * 1000)
                results.append(
                    {
                        "question": q,
                        "success": False,
                        "http_status": 0,
                        "execution_ms": duration_ms,
                        "row_count": 0,
                        "sql": "",
                        "natural_language_response": "",
                        "error": str(exc),
                    }
                )

    success_count = sum(1 for r in results if r["success"])
    fail_count = len(results) - success_count
    execution_values = [r["execution_ms"] for r in results if r["execution_ms"] is not None]

    summary = {
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "api_url": api_url,
        "total_queries": len(results),
        "success_count": success_count,
        "fail_count": fail_count,
        "success_rate": round((success_count / len(results)) * 100, 2) if results else 0.0,
        "avg_execution_ms": round(statistics.mean(execution_values), 2) if execution_values else None,
        "median_execution_ms": round(statistics.median(execution_values), 2) if execution_values else None,
        "results": results,
    }
    return summary


def write_outputs(output_dir: Path, summary: dict) -> tuple[Path, Path]:
    output_dir.mkdir(parents=True, exist_ok=True)

    ts = datetime.now(timezone.utc).strftime("%Y%m%d_%H%M%S")
    json_path = output_dir / f"benchmark_{ts}.json"
    csv_path = output_dir / f"benchmark_{ts}.csv"

    json_path.write_text(json.dumps(summary, indent=2, ensure_ascii=False), encoding="utf-8")

    fields = [
        "question",
        "success",
        "http_status",
        "execution_ms",
        "row_count",
        "sql",
        "natural_language_response",
        "error",
    ]
    with csv_path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fields)
        writer.writeheader()
        writer.writerows(summary["results"])

    return json_path, csv_path


def main() -> None:
    parser = argparse.ArgumentParser(description="Run benchmark queries against ai_backend /query endpoint.")
    parser.add_argument(
        "--api-url",
        default="http://localhost:8000/query",
        help="Target API URL (default: http://localhost:8000/query)",
    )
    parser.add_argument(
        "--api-key",
        required=True,
        help="Value for X-Internal-API-Key header",
    )
    parser.add_argument(
        "--queries-file",
        default=str(Path(__file__).parent / "benchmark_queries.json"),
        help="Path to JSON file containing list of NL questions",
    )
    parser.add_argument(
        "--output-dir",
        default=str(Path(__file__).parent.parent / "logs" / "benchmarks"),
        help="Directory for benchmark output files",
    )
    parser.add_argument(
        "--timeout-sec",
        type=float,
        default=60.0,
        help="Per-request timeout in seconds",
    )

    args = parser.parse_args()

    queries = load_queries(Path(args.queries_file))
    summary = run_benchmark(args.api_url, args.api_key, queries, args.timeout_sec)
    json_path, csv_path = write_outputs(Path(args.output_dir), summary)

    print(f"Total: {summary['total_queries']}")
    print(f"Success: {summary['success_count']}")
    print(f"Fail: {summary['fail_count']}")
    print(f"Success Rate: {summary['success_rate']}%")
    print(f"Avg Execution (ms): {summary['avg_execution_ms']}")
    print(f"Median Execution (ms): {summary['median_execution_ms']}")
    print(f"JSON: {json_path}")
    print(f"CSV: {csv_path}")


if __name__ == "__main__":
    main()
