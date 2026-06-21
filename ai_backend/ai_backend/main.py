import logging
import sys

import uvicorn
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from config import get_settings
from routers import health, query

# ─── Logging ─────────────────────────────────────────────────────────────────

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s  %(levelname)-8s  %(name)s  %(message)s",
    stream=sys.stdout,
)
logger = logging.getLogger(__name__)

# ─── App ─────────────────────────────────────────────────────────────────────

settings = get_settings()

app = FastAPI(
    title="OrderOps AI Backend",
    description=(
        "Text-to-SQL engine for the OrderTimeTracker system. "
        "Accepts natural language questions and returns SQL query results "
        "executed against a read-only view of the operational database."
    ),
    version="0.1.0",
    docs_url="/docs" if settings.app_env == "development" else None,
    redoc_url="/redoc" if settings.app_env == "development" else None,
)

# ─── CORS ─────────────────────────────────────────────────────────────────────
# In production, restrict allow_origins to the .NET backend host only.
app.add_middleware(
    CORSMiddleware,
    # Open CORS for all origins in local development.
    allow_origins=["*"],
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type", "Accept", "X-Internal-API-Key"],
    allow_credentials=False,
)

# ─── Routers ─────────────────────────────────────────────────────────────────

app.include_router(health.router)
app.include_router(query.router)


# ─── Entrypoint ──────────────────────────────────────────────────────────────

if __name__ == "__main__":
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=settings.app_port,
        reload=settings.app_env == "development",
        log_level="info",
    )
