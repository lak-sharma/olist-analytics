"""Load the nine Olist CSV source files into PostgreSQL raw schema.

Run from the project root:
    python scripts/01_load_raw.py

Each table is loaded into a temporary table and row-count validated before its
existing raw table is replaced. The nine-table pipeline is sequential, not one
single all-or-nothin
g transaction.
"""
from pathlib import Path

import pandas as pd
from sqlalchemy import text

from db_connection import get_engine
from logging_config import get_logger

ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = ROOT / "data" / "raw"
CHUNKSIZE = 50_000
log = get_logger("raw_load")

# Explicit mapping: only these expected source files are loaded.
FILE_TO_TABLE = {
    "olist_orders_dataset.csv": "orders",
    "olist_order_items_dataset.csv": "order_items",
    "olist_order_payments_dataset.csv": "order_payments",
    "olist_order_reviews_dataset.csv": "order_reviews",
    "olist_customers_dataset.csv": "customers",
    "olist_sellers_dataset.csv": "sellers",
    "olist_products_dataset.csv": "products",
    "olist_geolocation_dataset.csv": "geolocation",
    "product_category_name_translation.csv": "category_translation",
}


def load_one_file(engine, filename: str, table_name: str) -> tuple[int, int]:
    """Load one CSV to a temp table, validate row count, then replace its target."""
    path = RAW_DIR / filename       
    temp_table = f"load_{table_name}_temp"
    source_rows = 0

    log.info("Starting CSV load: %s -> raw.%s", filename, table_name)

    # Remove only this loader's own temporary table from a previous interrupted run.
    with engine.begin() as conn:
        conn.execute(text(f'DROP TABLE IF EXISTS raw."{temp_table}"'))

    try:
        for chunk in pd.read_csv(
            path,
            dtype=str,
            keep_default_na=False,
            encoding="utf-8-sig",
            chunksize=CHUNKSIZE,
        ):
            chunk.to_sql(
                temp_table,
                engine,
                schema="raw",
                if_exists="append",
                index=False,
                chunksize=5_000,
                method="multi",
            )
            source_rows += len(chunk)

        # Ensure an empty CSV still creates a table with the expected columns.
        if source_rows == 0:
            empty_frame = pd.read_csv(
                path, dtype=str, keep_default_na=False,
                encoding="utf-8-sig", nrows=0
            )
            empty_frame.to_sql(
                temp_table, engine, schema="raw", if_exists="replace", index=False
            )

        with engine.connect() as conn:
            database_rows = conn.execute(
                text(f'SELECT COUNT(*) FROM raw."{temp_table}"')
            ).scalar_one()

        if source_rows != database_rows:
            raise RuntimeError(
                f"Row-count mismatch for {filename}: CSV={source_rows}, "
                f"database={database_rows}. Existing raw.{table_name} was not replaced."
            )

        # PostgreSQL DDL is transactional here: drop + rename commit together.
        with engine.begin() as conn:
            conn.execute(text(f'DROP TABLE IF EXISTS raw."{table_name}"'))
            conn.execute(
                text(f'ALTER TABLE raw."{temp_table}" RENAME TO "{table_name}"')
            )

        log.info(
            "Validated raw.%s: CSV rows=%d database rows=%d",
            table_name, source_rows, database_rows
        )
        return source_rows, database_rows

    except Exception:
        log.exception("Failed while loading %s into raw.%s", filename, table_name)
        # Leave the existing target intact and remove an incomplete temp table.
        with engine.begin() as conn:
            conn.execute(text(f'DROP TABLE IF EXISTS raw."{temp_table}"'))
        raise


def main() -> None:
    if not RAW_DIR.is_dir():
        raise FileNotFoundError(f"Raw data folder does not exist: {RAW_DIR}")

    found = {path.name for path in RAW_DIR.glob("*.csv")}
    expected = set(FILE_TO_TABLE)
    missing = sorted(expected - found)
    unexpected = sorted(found - expected)

    if missing:
        raise FileNotFoundError(
            "Missing expected CSV files: " + ", ".join(missing)
        )
    if unexpected:
        log.warning("Unexpected CSV files will not be loaded: %s", ", ".join(unexpected))

    engine = get_engine()
    summary = []
    try:
        with engine.begin() as conn:
            conn.execute(text("CREATE SCHEMA IF NOT EXISTS raw"))

        for filename, table_name in FILE_TO_TABLE.items():
            csv_rows, db_rows = load_one_file(engine, filename, table_name)
            summary.append((filename, table_name, csv_rows, db_rows))

        report_path = ROOT / "docs" / "raw_load_validation.csv"
        report_path.parent.mkdir(parents=True, exist_ok=True)
        pd.DataFrame(
            summary,
            columns=["source_file", "raw_table", "CSV_rows", "database_rows"],
        ).to_csv(report_path, index=False)
        log.info("All nine raw tables loaded and validated.")
        log.info("Validation report saved: docs/raw_load_validation.csv")

    except Exception:
        log.exception("Raw data loading pipeline failed")
        raise
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
