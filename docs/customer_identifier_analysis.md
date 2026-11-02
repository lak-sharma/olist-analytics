# Customer Identifier Analysis

**Evidence basis:** `data/raw/olist_customers_dataset.csv` and `data/raw/olist_orders_dataset.csv`, independently profiled on 2 November 2026.

## Meaning
The handbook describes `customer_id` as the identifier for the customer/order record and `customer_unique_id` as the identifier intended to represent a customer across orders. The second identifier supports repeat-purchase analysis.

## Observed counts
| Check | Result |
|---|---:|
| Customer rows | 99,441 |
| Distinct `customer_id` | 99,441 |
| Distinct `customer_unique_id` | 96,096 |
| `customer_unique_id` values linked to multiple `customer_id` values | 2,997 |
| `customer_id` values linked to multiple `customer_unique_id` values | 0 |
| Unique customers with more than one joined order | 2,997 |
| Maximum orders for one `customer_unique_id` | 17 |

## Interpretation
The file supports the intended distinction: one `customer_unique_id` can be associated with multiple customer records, while each `customer_id` in this file maps to one unique customer identifier. The raw join finds repeat-order customers.

## Important policy not yet settled
The repeat-customer rate should be defined as unique customers with more than one **eligible** order divided by unique customers with at least one eligible order. The project has not documented the status inclusion policy or date window. The counts above include all order statuses and are not a final KPI.

## Pending database verification
The SQL in `sql/03_profilling_data.sql` contains checks for both mapping directions and orders per unique customer, but the archive has no saved query outputs. Re-run those queries against the current `raw` tables and record their results before signing off.
