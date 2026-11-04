# Data Quality Report

**Audit date:** 3 November 2026  
**Scope:** SQL quality-check script `05_quality_checks(1).sql` and the supplied exports in `result.zip`. Findings below are mapped using the SQL result column aliases and query logic.

The table retains the `Test ID | Test | Result | Status | Investigation / action` structure. `PASS` means the supplied SQL output supports the stated result, subject to the query's logic. `REVIEW` means the output is limited or the SQL needs correction. `NOT RUN` means no corresponding result was supplied.

| Test ID | Test | Result | Status | Investigation / action |
|---|---|---|---|---|
| DQ-001 | Candidate order key uniqueness | The query groups `staging.orders` by `order_id` and returns only NULL order IDs or duplicate groups. The query's result was not pasted/exported because it returned no rows: zero duplicate/NULL-key groups were reported. | PASS (query output) | Confirm the export is the complete output of query 1. The result supports no detected duplicate/NULL groups in this query, but does not provide a total row count. |
| DQ-002 | Required order fields | Result alias `missing_order_id` = **0**. The query found zero rows where `order_id` is NULL or an empty string in `staging.orders`. | PASS | Keep this result with the execution evidence. Note that whitespace-only strings are not tested by the current condition. |
| DQ-003 | Review score range 1–5 | Result alias `invalid_review_score` = **0**. No non-NULL `review_score` values outside 1–5 were counted in `staging.order_reviews`. | PASS | NULL review scores are excluded by the query and are not counted as invalid. If completeness matters, add a separate NULL-score check. |
| DQ-004 | Orphan order items | Result alias `orphan_order_items` = **0**. The supplied query returned zero, but it joins `staging.order_items` to `staging.order_items` using `order_id`, rather than joining items to `staging.orders`. | REVIEW | Correct the query to `LEFT JOIN staging.orders o USING (order_id)` and count rows where `o.order_id IS NULL`. Do not treat the current zero as valid evidence that every item has a matching order. |
| DQ-005 | Negative prices or freight | Query 5 selects rows where `price < 0 OR freight_value < 0`. The query's result was not pasted/exported because it returned no rows: zero negative-price/freight rows were reported. | PASS (query output) | Confirm the export is complete. The query checks negative values, not NULL values or non-numeric source values. |
| DQ-006 | Delivery chronology | Query 6 selects orders where delivery occurred before purchase, or estimated delivery was before purchase. The query's result was not pasted/exported because it returned no rows: zero chronology-violation rows were reported. | PASS (query output) | Confirm the export is complete. NULL timestamps do not satisfy these comparisons and are not assessed by this query. Missing delivery timestamps should be checked separately. |
| DQ-007 | Item revenue, freight and payment values by order | The export with columns `order_id`, `item_revenue`, `freight`, and `payment_value` contains **99,441 rows**. Summing the exported columns gives item revenue **13,591,643.70**, freight **2,251,909.54**, and payment value **16,008,872.12**. There are 775 NULL values in each item-derived column (`item_revenue` and `freight`) and 1 NULL in `payment_value`. | REVIEW | This query is a per-order comparison output, not a pass/fail test. The totals are not equal: item revenue + freight = **15,843,553.24**, which is **165,318.88 less** than payment value. Reconcile using the exact exported totals before sign-off. Inspect orders with NULL values and compare the item-plus-freight amount with payment value at order level. Do not join raw item rows directly to raw payment rows, as that can multiply amounts. |
| DQ-008 | Independent item and payment totals | The per-order export provides the totals above, but the supplied SQL does not return a single explicit reconciliation summary or an explicit mismatch count. | REVIEW | Add a separate summary query for independent totals and a mismatch query with a documented tolerance. Investigate payment adjustments, partial/multiple payments, cancellations, and orders with missing item/payment aggregates before deciding what equality should mean. |

## Overall assessment

The supplied result files provide evidence for the required-order-ID count (`missing_order_id = 0`), invalid-review-score count (`invalid_review_score = 0`), and the query output for candidate-key uniqueness, negative prices/freight, and delivery chronology. The orphan-item result is **not reliable as a referential-integrity test** because the current SQL self-joins `staging.order_items` instead of joining it to `staging.orders`.

The revenue query returned 99,441 per-order rows and exposes totals and NULL aggregates that should be investigated. A per-order output by itself does not establish that item revenue, freight, and payments reconcile. Therefore, the quality checks should not be considered fully signed off until the orphan query is corrected and the revenue differences and missing aggregates are reviewed.

## Result-file interpretation

The supplied `result.zip` contains four CSV exports:

- `data-1793705347654.csv` — identified by alias `missing_order_id`.
- `data-1793705380070.csv` — identified by alias `invalid_review_score`.
- `data-1793705389334.csv` — identified by alias `orphan_order_items`.
- `data-1793705425406.csv` — identified by columns `order_id`, `item_revenue`, `freight`, and `payment_value`.

The ZIP contains exports for the three named count aliases and the per-order revenue query. Per your result convention, the queries whose result was not pasted/exported are treated as returning zero rows. This interpretation applies to the candidate-key, negative-price/freight, and chronology queries because each returns only rows that meet a problem condition.

## Important SQL correction

The orphan-item query currently reads:

```sql
SELECT COUNT(*) AS orphan_order_items
FROM staging.order_items AS i
LEFT JOIN staging.order_items o USING(order_id)
WHERE o.order_id IS NULL;
```

Because the query joins the table to itself on `order_id`, it cannot test whether each order item has a matching row in `staging.orders`. Use this instead:

```sql
SELECT COUNT(*) AS orphan_order_items
FROM staging.order_items AS i
LEFT JOIN staging.orders AS o USING (order_id)
WHERE o.order_id IS NULL;
```

Run the corrected query and replace the current orphan-item result with its actual output.

## Revenue total arithmetic note

Using the sums calculated from the supplied per-order export:

- Item revenue: **13,591,643.70**
- Freight: **2,251,909.54**
- Item revenue + freight: **15,843,553.24**
- Payment value: **16,008,872.12**
- Payment value minus item revenue and freight: **165,318.88**

These totals are descriptive aggregates from the supplied export. The difference is a reconciliation finding to investigate, not proof by itself of an error, because the supplied query does not define the expected business rules for all payment and order cases.
