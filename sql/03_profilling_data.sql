--Checking rows in orders table 
SELECT COUNT(*) AS Rows from raw.orders;

--Checking the column name and there data type
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'raw' and Table_name = 'orders'
ORDER BY ordinal_position;

--Counting order status by there group
SELECT order_status, count(*) AS records
FROM raw.orders 
GROUP BY order_status
ORDER BY records DESC;

--counting blank, null,distinct order id
SELECT COUNT(*) AS rows,
       COUNT(*) FILTER(WHERE ORDER_ID IS NULL OR ORDER_ID ='') AS missing_rows,
	   COUNT(DISTINCT order_id) AS unique_orders
FROM raw.orders;

--Checking the order status and when the order was delivered 
SELECT order_status, MIN(order_purchase_timestamp) AS earliest_purchase,
	   MAX(order_purchase_timestamp) AS latest_purchase
FROM raw.orders
GROUP BY order_status
ORDER BY order_status;

--Counting rows, customer_ids and unique_customer_ids
SELECT COUNT(*) AS customer_rows,
	   COUNT(DISTINCT customer_id) AS distinct_customer_ids,
	   COUNT(DISTINCT customer_unique_id) AS distinct_unique_customer_ids
FROM RAW.customers;

-- Flagging data anomalies where a customer_id maps to more than 1 unique person
SELECT customer_id, COUNT(DISTINCT customer_unique_id) AS unique_ids
FROM raw.customers
GROUP BY customer_id
HAVING COUNT(DISTINCT customer_unique_id)>1
ORDER BY unique_ids;

-- Flagging data anomalies where a single customer_id has multiple unique people assigned to it
SELECT customer_id, COUNT(DISTINCT customer_unique_id) AS customer_record
FROM raw.customers
GROUP BY customer_id
HAVING COUNT(DISTINCT customer_unique_id)>1
ORDER BY customer_record;

SELECT * FROM RAW.ORDERS;

--Checking wheather reverse is true as well
SELECT customer_unique_id,
       COUNT(DISTINCT customer_id) AS customer_ids
FROM raw.customers
GROUP BY customer_unique_id
HAVING COUNT(DISTINCT customer_id) > 1;

--Orders per unique customer
SELECT c.customer_unique_id,
	   COUNT(DISTINCT o.order_id) AS order_per_customer
FROM raw.customers AS c
JOIN raw.orders AS o 
ON c.customer_id = o.customer_id
WHERE (c.customer_unique_id <> '') 
GROUP BY c.customer_unique_id
HAVING COUNT(DISTINCT o.order_id)>1
ORDER BY order_per_customer DESC;





