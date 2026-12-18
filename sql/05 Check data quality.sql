-- 05 Check data quality
-- These are diagnostic queries. Investigate returned records; do not auto-delete them.

-- 1. Duplicate or missing order primary keys.
SELECT order_id, COUNT(*) AS occurrences
FROM staging.orders
GROUP BY order_id
HAVING order_id IS NULL OR COUNT(*) > 1;

-- 2. Missing required order identifiers.
SELECT COUNT(*) AS missing_order_ids
FROM staging.orders
WHERE order_id IS NULL OR order_id = '';

-- 3. Invalid review scores (valid Olist scores are 1 through 5).
SELECT COUNT(*) AS invalid_review_scores
FROM staging.order_reviews
WHERE review_score IS NOT NULL
  AND review_score NOT BETWEEN 1 AND 5;

-- 4. Orphan order items (should be zero when the FK is successfully enforced).
SELECT COUNT(*) AS orphan_order_items
FROM staging.order_items AS i
LEFT JOIN staging.orders AS o USING (order_id)
WHERE o.order_id IS NULL;

-- 5. Negative item prices or freight. Inspect; do not delete automatically.
SELECT *
FROM staging.order_items
WHERE price < 0 OR freight_value < 0;

-- 6. Delivery chronology anomalies.
SELECT
    order_id,
    order_purchase_timestamp,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM staging.orders
WHERE (order_delivered_customer_date IS NOT NULL
       AND order_delivered_customer_date < order_purchase_timestamp)
   OR (order_estimated_delivery_date IS NOT NULL
       AND order_estimated_delivery_date < order_purchase_timestamp);

-- 7. Review key uniqueness. Add a primary key on review_id only if this returns no rows.
SELECT review_id, COUNT(*) AS occurrences
FROM staging.order_reviews
GROUP BY review_id
HAVING review_id IS NULL OR COUNT(*) > 1;

-- 8. Compare item amounts, freight and payment totals at order grain.
-- Difference is diagnostic, not automatically an error: payment totals can reflect
-- installments, vouchers, adjustments or other payment behavior.
WITH item_by_order AS (
    SELECT
        order_id,
        SUM(price) AS item_revenue,
        SUM(freight_value) AS freight_value
    FROM staging.order_items
    GROUP BY order_id
),
payment_by_order AS (
    SELECT
        order_id,
        SUM(payment_value) AS payment_value
    FROM staging.order_payments
    GROUP BY order_id
)
SELECT
    o.order_id,
    COALESCE(i.item_revenue, 0) AS item_revenue,
    COALESCE(i.freight_value, 0) AS freight_value,
    COALESCE(p.payment_value, 0) AS payment_value,
    COALESCE(p.payment_value, 0)
      - COALESCE(i.item_revenue, 0)
      - COALESCE(i.freight_value, 0) AS payment_minus_items_and_freight
FROM staging.orders AS o
LEFT JOIN item_by_order AS i USING (order_id)
LEFT JOIN payment_by_order AS p USING (order_id)
ORDER BY ABS(
    COALESCE(p.payment_value, 0)
    - COALESCE(i.item_revenue, 0)
    - COALESCE(i.freight_value, 0)
) DESC;

-- 9. Referential-integrity diagnostics for key relationships.
-- These should be zero if the foreign keys in SQL 04 were created successfully.
SELECT 'order_items_without_product' AS check_name, COUNT(*) AS issue_count
FROM staging.order_items i
LEFT JOIN staging.products p USING (product_id)
WHERE p.product_id IS NULL
UNION ALL
SELECT 'order_items_without_seller', COUNT(*)
FROM staging.order_items i
LEFT JOIN staging.sellers s USING (seller_id)
WHERE s.seller_id IS NULL
UNION ALL
SELECT 'orders_without_customer', COUNT(*)
FROM staging.orders o
LEFT JOIN staging.customers c USING (customer_id)
WHERE c.customer_id IS NULL;
