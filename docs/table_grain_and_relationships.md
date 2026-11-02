# Table Grain and Relationship Notes

## Grain register
| Table | Likely grain | Common join keys | Important caution |
|---|---|---|---|
| `orders` | One row per `order_id` | `customer_id`, `order_id` | Status and timestamps live here. `order_id` unique in supplied CSV. |
| `order_items` | One row per `order_id` + `order_item_id` | `order_id`, `product_id`, `seller_id` | Price and freight are item-line measures. |
| `order_payments` | One row per `order_id` + `payment_sequential` | `order_id` | Multiple payment rows per order. |
| `order_reviews` | Review record; `review_id` requires investigation | `order_id`, `review_id` | `review_id` repeats in the supplied file; orders can have multiple review rows. |
| `customers` | One row per `customer_id` | `customer_id`, `customer_unique_id` | `customer_unique_id` supports person-level repeat analysis. |
| `products` | One row per `product_id` | `product_id` | Product attributes may be missing. |
| `sellers` | One row per `seller_id` | `seller_id` | Seller location is not necessarily delivery location. |
| `geolocation` | ZIP-prefix/location observations | ZIP prefix | Repeated and exact duplicate rows exist. |
| `category_translation` | Category translation mapping | `product_category_name` | Verify key uniqueness and translation coverage. |

## Why direct fact-to-fact joins distort totals
Suppose one order has two item rows and two payment rows. Joining `order_items` directly to `order_payments` on `order_id` creates four rows for that order (2 × 2). Summing item prices after this join doubles item revenue; summing payment values doubles payment totals.

Use the handbook's safe pattern: aggregate each fact to a common order grain before joining, or analyze each fact independently.

```sql
WITH item_by_order AS (
  SELECT order_id, SUM(price) AS item_revenue,
         SUM(freight_value) AS freight
  FROM staging.order_items
  GROUP BY order_id
),
payment_by_order AS (
  SELECT order_id, SUM(payment_value) AS payment_value
  FROM staging.order_payments
  GROUP BY order_id
)
SELECT o.order_id, i.item_revenue, i.freight, p.payment_value
FROM staging.orders o
LEFT JOIN item_by_order i USING (order_id)
LEFT JOIN payment_by_order p USING (order_id);
```

## Validation still required
- Test the composite key `(order_id, order_item_id)`.
- Test `(order_id, payment_sequential)`.
- Investigate duplicate `review_id` values and define review grain.
- Validate orphan item-to-order, item-to-product and item-to-seller references.
- Verify category translation uniqueness and coverage.
- Document relationship cardinalities from query results, not assumptions.
