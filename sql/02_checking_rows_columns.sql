-- Checking tables 
SELECT * FROM raw.orders LIMIT 10;

--Checking the column and data type in it
SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
ORDER BY table_name, ordinal_position;

--Checking the numbers of rows 
SELECT 'orders' AS table_name,count(*) AS row_count FROM raw.orders
UNION ALL
SELECT 'order_items',COUNT(*) FROM raw.order_items
UNION ALL
SELECT 'order_payments',COUNT(*) FROM raw.order_payments
UNION ALL 
SELECT 'order_reviews',COUNT(*) FROM raw.order_reviews
UNION ALL
SELECT 'category_translation',COUNT(*) FROM raw.category_translation
UNION ALL
SELECT 'customers', COUNT(*) FROM raw.customers 
UNION ALL 
SELECT 'products', COUNT(*) FROM raw.products
UNION ALL
SELECT 'sellers', COUNT(*) FROM raw.sellers
UNION ALL 
SELECT 'geolocation', COUNT(*) FROM raw.geolocation;

--checking the distinct row in order_items
SELECT COUNT(*) AS rows,
	   COUNT(DISTINCT order_id) AS Distinct_orders_id,
	   COUNT(*) - COUNT(DISTINCT order_id) AS Extra_rows
FROM raw.order_items;


