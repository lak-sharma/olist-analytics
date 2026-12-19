# SQL workflow and execution order

Run the SQL files in numerical order from a PostgreSQL client after the database has been created and raw CSV tables have been loaded.

| File | Purpose | Notes |
|---|---|---|
| `00 Test database connection.sql` | Confirm connection and database context | Verify the selected database is `olist` (or your configured database). |
| `01 Create database schemas.sql` | Create `raw`, `staging` and `analytics` schemas | Safe schema setup. |
| `02 Inspect tables and columns.sql` | Inspect raw tables, columns, sample rows and key counts | Samples are limited to avoid unnecessarily large result sets. |
| `03 Profile data.sql` | Profile nulls, distinct values and key relationships | Treat source-specific customer ID mappings carefully. |
| `04 Create staging tables.sql` | Rebuild staging tables and analytics views' dependencies | Destructive to listed staging tables and listed analytics views. Back up first and check the active database. |
| `05 Check data quality.sql` | Run integrity and reconciliation diagnostics | Review returned counts and investigate nonzero results. |
| `06 Build analytical views.sql` | Create order-, product-, payment-, review- and customer-level views | Includes row-count and total checks. |
| `07 Answer business questions.sql` | Run the business questions and category/product contribution analysis | The final product-level query was added during documentation review; rerun this file to execute it. |

## Important warning for SQL 04

SQL 04 drops and recreates the project staging tables and a known list of analytics views. Do not run it against a production database or a database containing custom dependent objects unless you have backed it up and reviewed the drop list. It intentionally avoids `CASCADE`; an unlisted dependent object may cause the transaction to fail rather than being silently dropped. If a transaction fails, confirm it has rolled back before retrying.

## Validation after SQL 06

- `analytics.order_analysis` should have one row per order. Compare `COUNT(*)` and `COUNT(DISTINCT order_id)`.
- The sum of `analytics.order_value.item_revenue` should reconcile with the corresponding order-item price total for the same order population.
- The sum of `analytics.payment_by_order.payment_value` should reconcile with source payment totals.
- A payment-vs-item-revenue difference is not automatically an error; vouchers, installments, freight and payment adjustments mean the concepts differ.
- Verify customer repeat metrics using `customer_unique_id` and the same order-status filters across SQL, notebooks and Power BI.
