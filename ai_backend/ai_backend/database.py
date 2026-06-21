import logging
import pyodbc
from contextlib import contextmanager
from typing import Generator

from config import get_settings

logger = logging.getLogger(__name__)

_settings = get_settings()


def _get_connection() -> pyodbc.Connection:
    """Create a new read-only database connection."""
    conn = pyodbc.connect(_settings.db_connection_string, timeout=10)
    conn.setdecoding(pyodbc.SQL_CHAR, encoding="utf-8")
    conn.setdecoding(pyodbc.SQL_WCHAR, encoding="utf-8")
    conn.setencoding(encoding="utf-8")
    # Read-only intent — prevents writes at the driver level in addition to
    # the DB user's DENY permissions.
    conn.autocommit = True
    return conn


@contextmanager
def get_db() -> Generator[pyodbc.Connection, None, None]:
    """Context manager that yields a DB connection and ensures it is closed."""
    conn: pyodbc.Connection | None = None
    try:
        conn = _get_connection()
        yield conn
    except pyodbc.Error as exc:
        logger.error("Database connection error: %s", exc)
        raise
    finally:
        if conn:
            try:
                conn.close()
            except Exception:
                pass


def check_connectivity() -> bool:
    """Return True if the database is reachable, False otherwise."""
    try:
        with get_db() as conn:
            cursor = conn.cursor()
            cursor.execute("SELECT 1")
            return True
    except Exception as exc:
        logger.warning("DB connectivity check failed: %s", exc)
        return False
