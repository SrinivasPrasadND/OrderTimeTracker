import logging
from time import perf_counter
from fastapi import APIRouter, Depends, HTTPException, Security
from fastapi.security.api_key import APIKeyHeader
from pydantic import BaseModel, Field

from config import get_settings, Settings
from database import get_db
from llm import AzureLLMClient
from query_audit import log_query_event
from schema_introspection import build_schema_snapshot
from text2sql import (
    apply_sql_safety_policy_v1,
    build_natural_language_response_v1,
    generate_sql_v1,
)

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/query", tags=["Query"])

# ─── Auth ────────────────────────────────────────────────────────────────────

_api_key_header = APIKeyHeader(name="X-Internal-API-Key", auto_error=True)


def verify_internal_key(
    api_key: str = Security(_api_key_header),
    settings: Settings = Depends(get_settings),
) -> None:
    """Guard: only the .NET backend (or authorized callers) may reach this route."""
    if not settings.internal_api_key or api_key != settings.internal_api_key:
        raise HTTPException(status_code=403, detail="Forbidden: invalid API key")


# ─── Schemas ─────────────────────────────────────────────────────────────────

class QueryRequest(BaseModel):
    question: str = Field(
        ...,
        min_length=5,
        max_length=500,
        description="Natural language question about the order data.",
        examples=["How many orders are currently on hold?"],
    )
    context: dict | None = Field(
        default=None,
        description="Optional caller context (e.g. role, agentId) for scoping.",
    )


class QueryResponse(BaseModel):
    question: str
    sql: str
    columns: list[str]
    rows: list[list]
    row_count: int
    execution_ms: int
    natural_language_response: str


class LlmSmokeResponse(BaseModel):
    configured: bool
    deployment: str
    response: str


class SchemaColumn(BaseModel):
    name: str
    data_type: str
    nullable: bool
    ordinal: int


class SchemaTable(BaseModel):
    schema: str
    name: str
    columns: list[SchemaColumn]
    primary_keys: list[str]


class SchemaForeignKey(BaseModel):
    from_ref: str = Field(alias="from")
    to_ref: str = Field(alias="to")


class SchemaSnapshotResponse(BaseModel):
    table_count: int
    tables: list[SchemaTable]
    foreign_keys: list[SchemaForeignKey]


# ─── Endpoint ────────────────────────────────────────────────────────────────

@router.post(
    "",
    response_model=QueryResponse,
    summary="Natural language → SQL → results",
    dependencies=[Depends(verify_internal_key)],
)
def run_query(payload: QueryRequest):
    """Minimal v1 end-to-end Text2SQL flow: generate SQL, validate, execute."""
    logger.info("Received query request: %s", payload.question)

    settings = get_settings()
    llm = AzureLLMClient(settings)
    if not llm.is_configured():
        raise HTTPException(status_code=400, detail="Azure OpenAI settings are incomplete.")

    started = perf_counter()
    sql = ""
    columns: list[str] = []
    rows: list[list] = []
    natural_language_response = ""
    try:
        schema = build_schema_snapshot()
        sql = generate_sql_v1(llm, payload.question, schema)

        is_valid, reason, sql = apply_sql_safety_policy_v1(sql, schema)
        if not is_valid:
            raise HTTPException(status_code=400, detail=f"Generated SQL rejected: {reason}")

        with get_db() as conn:
            cursor = conn.cursor()
            cursor.execute(sql)
            data = cursor.fetchmany(200)
            columns = [col[0] for col in cursor.description] if cursor.description else []

        rows = [list(row) for row in data]
        try:
            natural_language_response = llm.generate_natural_language_answer(
                question=payload.question,
                columns=columns,
                rows=rows,
                row_count=len(rows),
            )
            if not natural_language_response:
                natural_language_response = build_natural_language_response_v1(
                    payload.question,
                    columns,
                    rows,
                )
        except Exception:
            logger.exception("LLM natural language summarization failed; using fallback")
            natural_language_response = build_natural_language_response_v1(
                payload.question,
                columns,
                rows,
            )

        elapsed_ms = int((perf_counter() - started) * 1000)
        logger.info("Query completed in %sms, rows=%s", elapsed_ms, len(rows))

        log_query_event(
            {
                "success": True,
                "question": payload.question,
                "sql": sql,
                "columns": columns,
                "rows": rows,
                "row_count": len(rows),
                "execution_ms": elapsed_ms,
                "natural_language_response": natural_language_response,
            }
        )

        return QueryResponse(
            question=payload.question,
            sql=sql,
            columns=columns,
            rows=rows,
            row_count=len(rows),
            execution_ms=elapsed_ms,
            natural_language_response=natural_language_response,
        )
    except HTTPException as exc:
        elapsed_ms = int((perf_counter() - started) * 1000)
        log_query_event(
            {
                "success": False,
                "question": payload.question,
                "sql": sql,
                "columns": columns,
                "rows": rows,
                "row_count": len(rows),
                "execution_ms": elapsed_ms,
                "natural_language_response": natural_language_response,
                "error": str(exc.detail),
                "status_code": exc.status_code,
            }
        )
        raise
    except Exception as exc:
        elapsed_ms = int((perf_counter() - started) * 1000)
        log_query_event(
            {
                "success": False,
                "question": payload.question,
                "sql": sql,
                "columns": columns,
                "rows": rows,
                "row_count": len(rows),
                "execution_ms": elapsed_ms,
                "natural_language_response": natural_language_response,
                "error": str(exc),
                "status_code": 502,
            }
        )
        logger.exception("Query execution failed")
        raise HTTPException(status_code=502, detail=f"Query execution failed: {exc}")


@router.get(
    "/llm-smoke",
    response_model=LlmSmokeResponse,
    summary="Azure OpenAI integration smoke test",
    dependencies=[Depends(verify_internal_key)],
)
def llm_smoke_test(settings: Settings = Depends(get_settings)):
    llm = AzureLLMClient(settings)
    if not llm.is_configured():
        raise HTTPException(
            status_code=400,
            detail="Azure OpenAI settings are incomplete.",
        )

    try:
        result = llm.smoke_test()
        return LlmSmokeResponse(
            configured=True,
            deployment=settings.azure_openai_deployment_name,
            response=result,
        )
    except Exception as exc:
        logger.exception("Azure OpenAI smoke test failed")
        raise HTTPException(status_code=502, detail=f"Azure OpenAI call failed: {exc}")


@router.get(
    "/schema",
    response_model=SchemaSnapshotResponse,
    summary="Schema introspection snapshot",
    dependencies=[Depends(verify_internal_key)],
)
def get_schema_snapshot():
    """Return current dbo schema metadata for SQL generation context."""
    try:
        return build_schema_snapshot()
    except Exception as exc:
        logger.exception("Schema introspection failed")
        raise HTTPException(status_code=502, detail=f"Schema introspection failed: {exc}")
