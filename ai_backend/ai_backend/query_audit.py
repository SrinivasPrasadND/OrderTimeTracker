import json
from datetime import datetime, timezone
from pathlib import Path
from typing import Any


_LOG_DIR = Path(__file__).parent / "logs"
_LOG_FILE = _LOG_DIR / "query_runs.jsonl"


def log_query_event(event: dict[str, Any]) -> None:
    """Append a query execution event as one JSON line for audit/replay."""
    _LOG_DIR.mkdir(parents=True, exist_ok=True)
    payload = {
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        **event,
    }
    with _LOG_FILE.open("a", encoding="utf-8") as f:
        f.write(json.dumps(payload, default=str) + "\n")
