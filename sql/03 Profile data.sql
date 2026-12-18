-- 03 Profile data
-- Read-only profiling queries for the raw layer.

-- 1. Total orders.
SELECT COUNT(*) AS order_rows
FROM raw.orders;

-- 2. Column names and source data types.
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
  AND table_name = 'orders'
ORDER BY ordinal_position;

-- 3. Order status distribution.
SELECT order_status, COUNT(*) AS order_count
FROM raw.orders
GROUP BY order_status
ORDER BY order_count DESC;

-- 4. Missing and distinct order identifiers.
-- NULLIF handles empty strings as missing values.
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE NULLIF(order_id, '') IS NULL) AS missing_order_ids,
    COUNT(DISTINCT NULLIF(order_id, '')) AS distinct_order_ids
FROM raw.orders;

-- 5. Purchase date range by order status.
SELECT
    order_status,
    MIN(NULLIF(order_purchase_timestamp, '')::timestamp) AS earliest_purchase,
    MAX(NULLIF(order_purchase_timestamp, '')::timestamp) AS latest_purchase
FROM raw.orders
GROUP BY order_status
ORDER BY order_status;

-- 6. Customer identifier counts.
SELECT
    COUNT(*) AS customer_rows,
    COUNT(DISTINCT NULLIF(customer_id, '')) AS distinct_customer_ids,
    COUNT(DISTINCT NULLIF(customer_unique_id, '')) AS distinct_unique_customer_ids
FROM raw.customers;

-- 7. A customer_id should identify one order-specific customer record.
-- Any returned rows should be investigated before adding/depending on a key.
SELECT
    customer_id,
    COUNT(DISTINCT NULLIF(customer_unique_id, '')) AS unique_people
FROM raw.customers
GROUP BY customer_id
HAVING customer_id IS NULL
    OR customer_id = ''
    OR COUNT(DISTINCT NULLIF(customer_unique_id, '')) > 1
ORDER BY unique_people DESC;

-- 8. The same customer_unique_id can map to multiple customer_id values.
-- This is expected in Olist because customer_id is order/address-specific;
-- customer_unique_id is the stable customer identifier.
SELECT
    customer_unique_id,
    COUNT(DISTINCT customer_id) AS customer_id_count
FROM raw.customers
WHERE NULLIF(customer_unique_id, '') IS NOT NULL
GROUP BY customer_unique_id
HAVING COUNT(DISTINCT customer_id) > 1
ORDER BY customer_id_count DESC;

-- 9. Orders per stable customer identity.
-- Exclude blank/null stable customer IDs and count distinct orders.
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS order_count
FROM raw.customers AS c
JOIN raw.orders AS o
    ON c.customer_id = o.customer_id
WHERE NULLIF(c.customer_unique_id, '') IS NOT NULL
GROUP BY c.customer_unique_id
HAVING COUNT(DISTINCT o.order_id) > 1
ORDER BY order_count DESC;
