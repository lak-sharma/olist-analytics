# KPI definitions and denominator rules

These definitions describe the intended analysis. Always use the same population and denominator in SQL, notebooks and Power BI.

| KPI | Definition | Important rule |
|---|---|---|
| Total orders | Distinct `order_id` in the selected order population | State whether this includes every status or only eligible statuses. |
| Eligible orders | Distinct orders with status not in `canceled`, `unavailable` | Do not label this as all orders. |
| Item revenue | Sum of `order_items.price` for eligible orders | Excludes freight. |
| Freight charges | Sum of `order_items.freight_value` for eligible orders | Report separately from item revenue. |
| Average order value | Eligible item revenue divided by eligible order count | Must use the same eligible-order population in numerator and denominator. |
| Unique customers | Distinct nonblank `customer_unique_id` in a stated order population | Clearly state whether all orders or eligible orders are used. |
| Repeat customers | Customers with more than one distinct eligible order | Count customers, not orders. |
| Repeat customer rate | Repeat customers divided by unique customers in the same population | Numerator and denominator must use identical eligibility rules. |
| On-time delivery rate | Delivered orders received on or before estimated delivery date divided by delivered orders with both dates | Exclude missing actual/estimated dates from numerator and denominator. |
| Late delivery rate | Delivered orders received after estimated delivery date divided by delivered orders with both dates | Should complement on-time rate when groups are exhaustive. |
| Average delivery time | Average elapsed time between purchase and delivery timestamps | State units (days) and include only delivered orders with valid timestamps. |
| Average review score | Average valid review score, normally 1–5 | Decide whether averaging review records or order-level averages; document it. |
| Category/product revenue share | Category or product item revenue divided by total eligible item revenue | Keep category and individual-product analysis distinct. |

## Reconciliation warning

The supplied dashboard screenshot shows 96,096 unique customers and a 3.12% repeat-customer rate. The CSV-based `Business_results.md` records 94,990 customers, 2,888 repeat customers and a 3.04% rate. These figures do not currently reconcile. The earlier project discussion also included a 96,096 customer count and a 2,888 repeat-customer count, which mathematically gives approximately 3.01%, not 3.12%. Do not publish a single value as final until the Power BI measure and SQL query use the same customer population and denominator.

## Suggested validation query

Run the repeat-customer query in `sql/07 Answer business questions.sql` and compare its `total_customers`, `repeat_customers` and `repeat_customer_rate_pct` to the corresponding Power BI cards under identical filters. Also verify whether the Power BI customer measure uses `customer_unique_id` rather than `customer_id`.
