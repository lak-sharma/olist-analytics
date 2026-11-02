"""Reusable PostgreSQL connection for the Olist project (SQLAlchemy + psycopg2).

Other scripts:
    from db_connection import get_engine, get_connection
    with get_connection() as conn:
        ...

Self-test (read-only; prints no secrets):
    python scripts/db_connection.py

Settings come from DB_URL in the project's .env file, for example
    postgresql+psycopg2://postgres:<PASSWORD>@localhost:5432/olist
If the password contains any of  @ : / ? # %  it must be percent-encoded in DB_URL.
"""
import os
import sys
from functools import lru_cache
from pathlib import Path

from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from sqlalchemy.engine import Engine, make_url
from sqlalchemy.exc import ArgumentError, OperationalError

ROOT = Path(__file__).resolve().parents[1]   # the olist-analytics folder, wherever you run from


class DatabaseConfigError(RuntimeError):
    """DB_URL is missing or unusable."""


def _load_url() -> str:
    load_dotenv(ROOT / ".env")
    url = os.getenv("DB_URL")
    if not url:
        raise DatabaseConfigError(
            "DB_URL is missing. Create .env in the project root (copy .env.example).")
    try:
        make_url(url)
    except ArgumentError:
        raise DatabaseConfigError(
            "DB_URL is not a valid database URL. If the password contains @ : / ? # or %, "
            "it must be percent-encoded.") from None
    return url


def safe_url() -> str:
    """The connection URL with the password hidden: safe to print or log."""
    return make_url(_load_url()).render_as_string(hide_password=True)


@lru_cache(maxsize=1)
def get_engine() -> Engine:
    """One shared engine per process (pool_pre_ping drops dead connections automatically)."""
    return create_engine(_load_url(), pool_pre_ping=True)


def get_connection():
    """Use as a context manager:  with get_connection() as conn: conn.execute(text(...))"""
    return get_engine().connect()


def check_connection() -> dict:
    """Run harmless read-only queries and return the facts. Raises ConnectionError on failure."""
    try:
        with get_connection() as conn:
            database, user, version = conn.execute(
                text("SELECT current_database(), current_user, version()")).one()
            schemas = conn.execute(text(
                "SELECT schema_name FROM information_schema.schemata "
                "WHERE schema_name IN ('raw', 'staging', 'analytics') ORDER BY schema_name" 
            )).scalars().all()
    except OperationalError as exc:
        # exc.orig is the driver's own message (host, port, reason); it never contains the password
        first_line = str(exc.orig).strip().splitlines()[0] if exc.orig else "unknown error"
        raise ConnectionError(f"Could not connect to {safe_url()} -> {first_line}") from None
    return {"database": database, "user": user, "version": version, "schemas": schemas}


if __name__ == "__main__":
    try:
        info = check_connection()
    except (DatabaseConfigError, ConnectionError) as exc:
        sys.exit(f"CONNECTION FAILED: {exc}")
    print("Connection URL :", safe_url())
    print("Database       :", info["database"])
    print("Connected user :", info["user"])
    print("Server version :", info["version"])
    print("Project schemas:", info["schemas"])
    print("Database connection test complete.")
