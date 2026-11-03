# Staging Validation Report

## Evidence
- `sql/04_create_staging.sql` contains `CREATE TABLE AS SELECT` transformations for orders, order items, payments, customers, products, sellers, reviews and category translations.
- It includes checks for raw versus staging orders row counts, order-status distribution, invalid review scores and missing delivered timestamps.
- The archive contains no staging execution log, query result export or saved raw-versus-staging comparison report.

## Code review findings
1. The `staging.orders` script aliases `order_approved_at` as `order_purchase_at`, which makes the staged column name inconsistent with the source field name `order_approved_at` and the intended dictionary naming.
2. Product description length is aliased with the source misspelling retained as `product_description_lenght`; the data dictionary uses `product_description_length`.
3. Review title is aliased as `review_comments_title`, which differs from the source column name `review_comment_title`.
4. The file comments include row counts but comments are not execution evidence.
5. The script contains `DROP TABLE IF EXISTS` statements; understand dependencies and back up any work before rerunning.

## Validation matrix
| Validation | Required evidence | Current status |
|---|---|---|
| Raw vs staging row counts for all staged tables | Actual query results per table | NOT RUN / not supplied |
| Empty-string to NULL changes | Raw empty counts compared with staging NULL counts | NOT RUN |
| Data type conversions | `information_schema.columns` output for staging | NOT RUN |
| Invalid review scores | Actual count from staging | NOT RUN |
| Failed timestamp/numeric casts | Invalid source-value investigation | NOT RUN |
| Delivery-date missingness by status | Staging query output | NOT RUN |

## Decision
Staging SQL is authored, but staging creation and validation are **not verified as complete**. Correct inconsistent aliases, run the script in a controlled environment, and capture the actual outputs before marking Section 12 complete.
