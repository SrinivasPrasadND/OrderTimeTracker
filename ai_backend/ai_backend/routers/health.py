from fastapi import APIRouter
from database import check_connectivity

router = APIRouter(prefix="/health", tags=["Health"])


@router.get("", summary="Health check")
def health_check():
    """
    Returns service liveness and database connectivity status.
    Used by Docker / load balancers and the .NET proxy start-up check.
    """
    db_ok = check_connectivity()
    return {
        "status": "ok" if db_ok else "degraded",
        "service": "ai_backend",
        "database": "connected" if db_ok else "unreachable",
    }
