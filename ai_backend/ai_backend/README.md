# AI Backend (FastAPI Text2SQL)

This service is a standalone AI backend for OrderTimeTracker.
It converts natural-language questions into SQL, executes the SQL against the configured local SQL Server, and returns both tabular and human-readable responses.

## What Is Implemented

- FastAPI service scaffold with health route
- SQL Server connectivity using read-only user
- Azure OpenAI integration (smoke-tested)
- Schema introspection module (dbo tables, columns, PK/FK)
- Minimal end-to-end `/query` flow:
  - NL question -> SQL generation (LLM)
  - SQL safety checks (v1 basic rules)
  - SQL execution (read-only connection)
  - Natural-language response generation from LLM using result rows
- Internal API key guard on protected endpoints

## Folder Overview

- `main.py`: app setup, CORS, router wiring
- `config.py`: typed settings from `.env`
- `database.py`: DB connection and connectivity checks
- `llm.py`: Azure OpenAI client, smoke test, result summarizer
- `schema_introspection.py`: schema snapshot builder
- `text2sql.py`: SQL prompt builder + v1 safety validator
- `routers/health.py`: `/health`
- `routers/query.py`: `/query`, `/query/llm-smoke`, `/query/schema`

## Prerequisites

- Python 3.11+
- SQL Server reachable at configured host/port
- Azure OpenAI deployment configured
- Root virtual environment at project root: `.venv`

## Configuration

Create/update `ai_backend/.env`.

Required values:

- `DB_SERVER`
- `DB_NAME`
- `DB_DRIVER`
- `DB_AUTH_MODE`
- `AZURE_OPENAI_ENDPOINT`
- `AZURE_OPENAI_API_KEY`
- `AZURE_OPENAI_MODEL` or `AZURE_OPENAI_DEPLOYMENT`
- `AZURE_OPENAI_API_VERSION`
- `INTERNAL_API_KEY`

Notes:

- Set `DB_AUTH_MODE=windows` to use the current Windows user against a local SQL Server instance.
- If you need SQL authentication instead, set `DB_AUTH_MODE=sql` and provide `DB_USER` and `DB_PASSWORD`.
- `DB_SERVER` can point to a local default instance (`localhost`) or a named instance (`localhost\\SQLEXPRESS`).
- `AZURE_OPENAI_MODEL` is supported as an alias for deployment name.

## Run Locally

From repo root:

```powershell
cd "ai_backend"
..\.venv\Scripts\python.exe main.py
```

Service starts on `http://localhost:8000` by default.

## Test Endpoints

Use your configured internal API key.

### Health

```powershell
Invoke-RestMethod -Uri "http://localhost:8000/health" -Method GET | ConvertTo-Json
```

### Azure LLM Smoke

```powershell
$headers=@{ "X-Internal-API-Key"="<your-internal-api-key>" }
Invoke-RestMethod -Uri "http://localhost:8000/query/llm-smoke" -Method GET -Headers $headers | ConvertTo-Json
```

### Schema Snapshot

```powershell
$headers=@{ "X-Internal-API-Key"="<your-internal-api-key>" }
Invoke-RestMethod -Uri "http://localhost:8000/query/schema" -Method GET -Headers $headers | ConvertTo-Json -Depth 4
```

### End-to-End Query

```powershell
$headers=@{ "X-Internal-API-Key"="<your-internal-api-key>" }
$body='{"question":"How many orders are currently on hold?"}'
Invoke-RestMethod -Uri "http://localhost:8000/query" -Method POST -Headers $headers -ContentType "application/json" -Body $body | ConvertTo-Json -Depth 8
```

Expected response fields:

- `question`
- `sql`
- `columns`
- `rows`
- `row_count`
- `natural_language_response`

## Current Guardrails (v1)

- Only `SELECT` or `WITH` queries are allowed
- Multi-statement SQL is blocked
- Common DDL/DML keywords are blocked
- Read-only DB user is used for execution

## Benchmark Script (Reusable Eval)

Run a repeatable benchmark against `/query` using the default 10 NL questions:

```powershell
cd "ai_backend"
..\.venv\Scripts\python.exe scripts\run_benchmark.py --api-key "<your-internal-api-key>"
```

Use a custom query set:

```powershell
cd "ai_backend"
..\.venv\Scripts\python.exe scripts\run_benchmark.py --api-key "<your-internal-api-key>" --queries-file "scripts\benchmark_queries.json"
```

Outputs:

- JSON summary: `ai_backend/logs/benchmarks/benchmark_YYYYMMDD_HHMMSS.json`
- CSV rows: `ai_backend/logs/benchmarks/benchmark_YYYYMMDD_HHMMSS.csv`

Each row includes:

- `question`
- `success`
- `http_status`
- `execution_ms`
- `row_count`
- `sql`
- `natural_language_response`
- `error`

## Next Steps

- Strengthen SQL validator (stricter parsing and policy checks)
- Add .NET proxy integration
- Add end-to-end tests and runbook
- Improve prompt quality and evaluation dataset
