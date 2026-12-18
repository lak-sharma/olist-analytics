-- 00_vscode_connection_test.sql
-- READ-ONLY smoke test for the VS Code <-> PostgreSQL connection.
-- Select ONE query at a time, run it, and record the result in
-- docs/vscode_postgresql_setup.md. Nothing here creates, changes or deletes anything.
-- (Row counts and sample rows also exist in 02_checking_rows_columns.sql.)

-- Test 1: which database am I connected to? (expected: olist)
SELECT current_database() AS database_name;

-- Test 2: which user am I connected as? (expected: postgres)
SELECT current_user AS connected_user;

-- Test 3: PostgreSQL server version (record the real value)
SELECT version();

-- Test 4: are the three project schemas visible?
SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN ('raw', 'staging', 'analytics')
ORDER BY schema_name;

-- Test 5: which tables exist in the project schemas?
SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema IN ('raw', 'staging', 'analytics')
  AND table_type = 'BASE TABLE'
ORDER BY table_schema, table_name;

-- Test 6: sample rows from raw.orders
SELECT * FROM raw.orders LIMIT 10;

-- Test 7: row counts of the raw tables (compare with logs/raw_load.log and docs/raw_load_validation.csv)
SELECT 'orders' AS table_name, COUNT(*) AS row_count FROM raw.orders
UNION ALL SELECT 'order_items', COUNT(*) FROM raw.order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM raw.order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM raw.order_reviews
UNION ALL SELECT 'customers', COUNT(*) FROM raw.customers
UNION ALL SELECT 'sellers', COUNT(*) FROM raw.sellers
UNION ALL SELECT 'products', COUNT(*) FROM raw.products
UNION ALL SELECT 'geolocation', COUNT(*) FROM raw.geolocation
UNION ALL SELECT 'category_translation', COUNT(*) FROM raw.category_translation
ORDER BY table_name;

-- Test 8: order status distribution (the workflow example)
SELECT order_status, COUNT(*) AS total_orders
FROM raw.orders
GROUP BY order_status
ORDER BY total_orders DESC;
