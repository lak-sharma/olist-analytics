-- 02 Inspect tables and columns
-- Read-only inspection of the raw layer.

-- 1. Preview a small sample. Avoid selecting the whole table.
SELECT *
FROM raw.orders
LIMIT 10;

-- 2. Inspect all raw columns and their PostgreSQL data types.
SELECT
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
ORDER BY table_name, ordinal_position;

-- 3. Compare raw row counts with docs/raw_load_validation.csv.
SELECT 'orders' AS table_name, COUNT(*) AS row_count FROM raw.orders
UNION ALL SELECT 'order_items', COUNT(*) FROM raw.order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM raw.order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM raw.order_reviews
UNION ALL SELECT 'category_translation', COUNT(*) FROM raw.category_translation
UNION ALL SELECT 'customers', COUNT(*) FROM raw.customers
UNION ALL SELECT 'products', COUNT(*) FROM raw.products
UNION ALL SELECT 'sellers', COUNT(*) FROM raw.sellers
UNION ALL SELECT 'geolocation', COUNT(*) FROM raw.geolocation
ORDER BY table_name;

-- 4. Understand the grain of order_items.
-- Multiple rows per order are expected because one order can contain many items.
SELECT
    COUNT(*) AS item_rows,
    COUNT(DISTINCT NULLIF(order_id, '')) AS distinct_orders,
    COUNT(DISTINCT (NULLIF(order_id, ''), NULLIF(order_item_id, ''))) AS distinct_order_item_pairs,
    COUNT(*) - COUNT(DISTINCT (NULLIF(order_id, ''), NULLIF(order_item_id, ''))) AS duplicate_order_item_pairs
FROM raw.order_items;

-- 5. Inspect a small sample of item rows.
SELECT *
FROM raw.order_items
ORDER BY order_id, order_item_id
LIMIT 20;
