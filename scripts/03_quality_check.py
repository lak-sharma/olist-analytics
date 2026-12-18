"""Run basic staging data-quality checks against PostgreSQL."""
from db_connection import get_connection
from logging_config import get_logger
from sqlalchemy import text

log = get_logger("quality")

CHECKS = {
    "duplicate_order_id_groups": """
        SELECT COUNT(*)
        FROM (
            SELECT order_id
            FROM staging.orders
            WHERE order_id IS NOT NULL
            GROUP BY order_id
            HAVING COUNT(*) > 1
        ) AS duplicate_groups
    """,
    "missing_order_ids": """
        SELECT COUNT(*)
        FROM staging.orders
        WHERE order_id IS NULL
    """,
    "invalid_review_scores": """
        SELECT COUNT(*)
        FROM staging.order_reviews
        WHERE review_score IS NOT NULL
          AND review_score NOT BETWEEN 1 AND 5
    """,
}


def main() -> None:
    try:
        with get_connection() as conn:
            for check_name, sql in CHECKS.items():
                count = conn.execute(text(sql)).scalar_one()
                log.info("Check=%s issue_count=%d", check_name, count)
        log.info("Staging data-quality checks completed")
    except Exception:
        log.exception(
            "Data-quality checks failed. Confirm staging tables exist and SQL is valid."
        )
        raise


if __name__ == "__main__":
    main()
