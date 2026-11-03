# Data Quality Checks — Test Register

 Data Quality Checks tests are documented below. `NOT RUN` means no actual staging SQL/Python result is present in the supplied archive.

| Test ID | Test | Method / acceptance logic | Current status |
|---|---|---|---|
| DQ-001 | Raw CSV count matches raw table count | Compare CSV and raw table counts | PASS for historical log reconciliation (9/9); current database not re-queried |
| DQ-002 | Orders key uniqueness | Find NULL or duplicate `staging.orders.order_id` | NOT RUN |
| DQ-003 | Orphan item order IDs | LEFT JOIN staging order_items to staging orders; count unmatched | NOT RUN |
| DQ-004 | Review scores in 1–5 range | Count non-NULL scores outside 1–5 | NOT RUN in staging; raw CSV scan found 0 invalid values |
| DQ-005 | Revenue totals stable across joins | Compare independent item/payment totals with safely aggregated joins | NOT RUN |

## Additional Section 13.1 checks
| Check | Required interpretation | Current status |
|---|---|---|
| Required order fields | Count missing `order_id` | NOT RUN in staging |
| Negative prices or freight | Investigate; do not auto-delete | NOT RUN |
| Delivery chronology | Inspect impossible date ordering | NOT RUN |
| Independent item and payment totals | Calculate separately before any combined view | NOT RUN |

## Code review issues to fix before execution
- In `sql/05_quality_checks.sql`, the orphan-item query joins `staging.order_items` to itself with an INNER JOIN and then tests the joined alias for NULL. This cannot detect orphan orders. It should LEFT JOIN `staging.orders` on `order_id` and test `o.order_id IS NULL`.
- The SQL file does not label the checks with the DQ identifiers used in `quality_report.md` or save results.
- `scripts/03_quality_check.py` labels the review-score range query as `"Invalid Order_ids"`; the query itself checks invalid review scores. Its duplicate-order query counts duplicate groups, not duplicate rows.
- The SQL scripts reference `staging.*`, but the archive does not prove staging tables currently exist.

## Execution rule
Do not mark a check PASS solely because its query is present. Run it, capture the actual result, investigate non-zero results, and record an owner/date and next action.
