"""Reusable PostgreSQL connection helpers for the Olist analytics project.

Run a read-only connection test with:
    python scripts/db_connection.py

The connection string is read from DB_URL in the project-root .env file.
Never print or log the unmasked connection string.
"""
import os
import sys
from functools import lru_cache
from pathlib import Path

from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from sqlalchemy.engine import Engine, make_url
from sqlalchemy.exc import ArgumentError, OperationalError

from logging_config import get_logger

ROOT = Path(__file__).resolve().parents[1]
log = get_logger("database")


class DatabaseConfigError(RuntimeError):
    """DB_URL is missing or is not a valid SQLAlchemy database URL."""


def _load_url() -> str:
    load_dotenv(ROOT / ".env")
    url = os.getenv("DB_URL")
    if not url:
        raise DatabaseConfigError(
            "DB_URL is missing. Create .env in the project root using .env.example."
        )
    try:
        make_url(url)
    except ArgumentError:
        raise DatabaseConfigError(
            "DB_URL is not a valid database URL. URL-encode special characters "
            "in the password when required."
        ) from None
    return url


def safe_url() -> str:
    """Return DB_URL with its password hidden."""
    return make_url(_load_url()).render_as_string(hide_password=True)


@lru_cache(maxsize=1)
def get_engine() -> Engine:
    """Return one reusable SQLAlchemy engine for this Python process."""
    return create_engine(_load_url(), pool_pre_ping=True)


def get_connection():
    """Return a SQLAlchemy connection; use it as a context manager."""
    return get_engine().connect()


def check_connection() -> dict:
    """Run read-only checks and return database identity and project schemas."""
    try:
        with get_connection() as conn:
            database, user, version = conn.execute(
                text("SELECT current_database(), current_user, version()")
            ).one()
            schemas = conn.execute(
                text(
                    "SELECT schema_name FROM information_schema.schemata "
                    "WHERE schema_name IN ('raw', 'staging', 'analytics') "
                    "ORDER BY schema_name"
                )
            ).scalars().all()
    except OperationalError as exc:
        # Log the driver reason only; never log the raw URL or password.
        reason = str(exc.orig).strip().splitlines()[0] if exc.orig else "unknown error"
        try:
            masked_url = safe_url()
        except Exception:
            masked_url = "<database URL unavailable>"
        log.error("Database connection failed for %s: %s", masked_url, reason)
        raise ConnectionError(
            f"Could not connect to {masked_url}: {reason}"
        ) from None
    except Exception:
        log.exception("Unexpected error during database connection check")
        raise

    log.info("Database connection successful; database=%s user=%s", database, user)
    log.info("Available project schemas: %s", ", ".join(schemas) or "none")
    return {
        "database": database,
        "user": user,
        "version": version,
        "schemas": schemas,
    }


if __name__ == "__main__":
    try:
        info = check_connection()
    except (DatabaseConfigError, ConnectionError) as exc:
        log.error("Connection test failed: %s", exc)
        sys.exit(1)

    print("Database       :", info["database"])
    print("Connected user :", info["user"])
    print("Server version :", info["version"])
    print("Project schemas:", info["schemas"])
    print("Database connection test complete.")
