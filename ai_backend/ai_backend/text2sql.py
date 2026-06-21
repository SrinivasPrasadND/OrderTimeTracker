import re
from datetime import datetime, timezone
from typing import Any

from llm import AzureLLMClient


_BLOCKED_KEYWORDS = {
    "INSERT",
    "UPDATE",
    "DELETE",
    "DROP",
    "ALTER",
    "TRUNCATE",
    "MERGE",
    "EXEC",
    "EXECUTE",
    "CREATE",
    "GRANT",
    "REVOKE",
    "DENY",
}


_SMART_CHAR_MAP = {
    "\u2018": "'",
    "\u2019": "'",
    "\u201c": '"',
    "\u201d": '"',
    "\u2013": "-",
    "\u2014": "-",
    "\u00a0": " ",
}


def _schema_to_prompt_text(schema_snapshot: dict[str, Any], max_tables: int = 12) -> str:
    tables = schema_snapshot.get("tables", [])[:max_tables]
    fks = schema_snapshot.get("foreign_keys", [])

    lines: list[str] = []
    lines.append("Schema (dbo):")
    for table in tables:
        col_parts = []
        for col in table.get("columns", []):
            col_parts.append(f"{col['name']} ({col['data_type']})")
        pk = ", ".join(table.get("primary_keys", [])) or "None"
        lines.append(f"- {table['schema']}.{table['name']}: {', '.join(col_parts)}; PK: {pk}")

    if fks:
        lines.append("Foreign Keys:")
        for fk in fks[:30]:
            lines.append(f"- {fk['from']} -> {fk['to']}")

    return "\n".join(lines)


def _extract_sql(text: str) -> str:
    if not text:
        return ""

    fenced = re.search(r"```(?:sql)?\s*(.*?)```", text, re.IGNORECASE | re.DOTALL)
    candidate = fenced.group(1).strip() if fenced else text.strip()

    # Keep only first statement for v1 simplicity.
    if ";" in candidate:
        first = candidate.split(";", 1)[0].strip()
        candidate = first

    return candidate


def _normalize_sql_text(sql: str) -> str:
    normalized = sql
    for bad, good in _SMART_CHAR_MAP.items():
        normalized = normalized.replace(bad, good)
    # Drop non-printable characters that can break driver parsing.
    normalized = "".join(ch for ch in normalized if ch == "\n" or ch == "\t" or ord(ch) >= 32)
    return normalized.strip()


def _extract_table_references(sql: str) -> list[tuple[str | None, str]]:
    refs: list[tuple[str | None, str]] = []
    pattern = re.compile(
        r"\b(?:FROM|JOIN)\s+((?:\[[^\]]+\]|[A-Za-z_][\w]*)\.)?(\[[^\]]+\]|[A-Za-z_][\w]*)",
        re.IGNORECASE,
    )
    for match in pattern.finditer(sql):
        schema_part = match.group(1)
        table_part = match.group(2)

        schema_name: str | None = None
        if schema_part:
            schema_name = schema_part[:-1]  # remove trailing dot
            schema_name = schema_name.strip("[]").lower()

        table_name = table_part.strip("[]")
        refs.append((schema_name, table_name))
    return refs


def _extract_cte_names(sql: str) -> set[str]:
    cte_names: set[str] = set()
    with_match = re.search(r"\bWITH\b(.*)\bSELECT\b", sql, re.IGNORECASE | re.DOTALL)
    if not with_match:
        return cte_names

    with_block = with_match.group(1)
    for name in re.findall(r"\b([A-Za-z_][\w]*)\s+AS\s*\(", with_block, re.IGNORECASE):
        cte_names.add(name.lower())
    return cte_names


def validate_sql_v1(sql: str) -> tuple[bool, str]:
    if not sql:
        return False, "Empty SQL generated"

    compact = sql.strip()
    upper = compact.upper()

    if not upper.startswith("SELECT") and not upper.startswith("WITH"):
        return False, "Only SELECT statements are allowed"

    if ";" in compact:
        return False, "Multiple statements are not allowed"

    for kw in _BLOCKED_KEYWORDS:
        if re.search(rf"\b{kw}\b", upper):
            return False, f"Blocked keyword detected: {kw}"

    return True, "ok"


def apply_sql_safety_policy_v1(
    sql: str,
    schema_snapshot: dict[str, Any],
) -> tuple[bool, str, str]:
    """
    Apply stricter v1 policy checks and return a safe SQL string when valid.
    Returns: (is_valid, reason, prepared_sql)
    """
    prepared_sql = _normalize_sql_text(sql)
    is_valid, reason = validate_sql_v1(prepared_sql)
    if not is_valid:
        return False, reason, prepared_sql

    if "--" in prepared_sql or "/*" in prepared_sql or "*/" in prepared_sql:
        return False, "SQL comments are not allowed", prepared_sql

    upper = prepared_sql.upper()
    if "INFORMATION_SCHEMA" in upper or re.search(r"\bSYS\.", upper):
        return False, "System metadata queries are not allowed", prepared_sql

    allowed_tables = {
        t.get("name", "").lower()
        for t in schema_snapshot.get("tables", [])
        if t.get("name")
    }
    cte_names = _extract_cte_names(prepared_sql)
    refs = _extract_table_references(prepared_sql)
    for schema_name, table_name in refs:
        if table_name.lower() in cte_names:
            continue
        if schema_name and schema_name != "dbo":
            return False, f"Only dbo schema is allowed (found: {schema_name})", prepared_sql
        if table_name.lower() not in allowed_tables:
            return False, f"Table is not in allowed schema snapshot: {table_name}", prepared_sql

    return True, "ok", prepared_sql


def generate_sql_v1(
    llm: AzureLLMClient,
    question: str,
    schema_snapshot: dict[str, Any],
    now_utc: datetime | None = None,
) -> str:
    if now_utc is None:
        now_utc = datetime.now(timezone.utc)

    schema_text = _schema_to_prompt_text(schema_snapshot)

    system_prompt = (
        "You are a SQL Server expert for OrderOperationsDB. "
        "Generate a single safe SELECT query only. "
        "Do not include explanations. Return SQL only."
    )

    user_prompt = (
        f"Current UTC timestamp: {now_utc.isoformat()}\n"
        "Rules:\n"
        "1) Only SELECT/CTE queries.\n"
        "2) Use SQL Server syntax.\n"
        "3) Prefer dbo schema tables only.\n"
        "4) Add TOP 200 unless the question asks for a specific limit.\n"
        "5) Never use DDL or DML.\n\n"
        f"{schema_text}\n\n"
        f"Question: {question}\n"
        "SQL:"
    )

    client = llm._client()
    response = client.chat.completions.create(
        model=llm.settings.azure_openai_deployment_name,
        messages=[
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": user_prompt},
        ],
        temperature=0,
        max_completion_tokens=500,
    )

    content = response.choices[0].message.content or ""
    return _extract_sql(content)


def build_natural_language_response_v1(
    question: str,
    columns: list[str],
    rows: list[list[Any]],
) -> str:
    """Create a concise human-readable summary from SQL results."""
    row_count = len(rows)
    if row_count == 0:
        return "No matching records were found for your question."

    # Common case: single scalar answer (count/sum/avg/etc.)
    if row_count == 1 and len(columns) == 1:
        value = rows[0][0]
        return f"The answer is {value}."

    preview_rows = rows[:3]
    preview_text = "; ".join(
        ", ".join(f"{columns[i]}={r[i]}" for i in range(min(len(columns), len(r))))
        for r in preview_rows
    )

    if row_count <= 3:
        return f"Found {row_count} rows. {preview_text}."

    return (
        f"Found {row_count} rows. Showing highlights from the first 3 rows: "
        f"{preview_text}."
    )
