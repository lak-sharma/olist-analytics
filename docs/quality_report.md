# Data Quality Report

**Report date:** 3 November 2026  
**Scope:** Raw-load reconciliation and staging-level quality checks  
**Result status values:** PASS, FAIL, REVIEW, NOT RUN.

| Test ID | Test | Result | Status | Investigation / action |
|---|---|---|---|---|
| DQ-001 | Raw CSV count matches raw table count | All 9 CSV counts match the historical database counts in `logs/raw_load.log` | PASS | Successful historical load entries dated 2026-10-31 and 2026-11-03; re-query the current database before relying on present state. |
| DQ-002 | Orders key uniqueness | No staging query result supplied | NOT RUN | Run the uniqueness query against `staging.orders`; record NULL and duplicate counts. |
| DQ-003 | Orphan item order IDs | No valid staging query result supplied; current SQL implementation is incorrect | NOT RUN | Correct the LEFT JOIN to `staging.orders`, then execute and inspect unmatched records. |
| DQ-004 | Review scores in 1–5 range | Raw CSV scan: 0 invalid non-empty scores; staging SQL output absent | NOT RUN | Run the score-range check on `staging.order_reviews`; compare with the raw-file observation. |
| DQ-005 | Revenue totals stable across joins | No independent totals or join comparison output supplied | NOT RUN | Compute item and payment totals independently, then compare with safely aggregated order-level results. |
| DQ-006 | Required order fields | No staging query result supplied | NOT RUN | Run missing `order_id` check. |
| DQ-007 | Negative prices or freight | No query result supplied | NOT RUN | Run the negative-value investigation; do not auto-delete. |
| DQ-008 | Delivery chronology | No query result supplied | NOT RUN | Run date chronology query and investigate returned records. |
| DQ-009 | Independent item and payment totals | SQL statements exist but no result values supplied | NOT RUN | Execute separately and record both totals. |

## Overall assessment
The historical raw-load row-count reconciliation passes. The staging-level quality suite is not yet demonstrated as executed. Therefore, the project does **not** have a completed overall data-quality sign-off as of this report.

## Outstanding action ownership
The archive does not record a named decision owner for unresolved tests. Owner and execution date must be filled in by the project operator when the tests are run.
