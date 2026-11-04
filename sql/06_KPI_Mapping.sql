--Count distinct orders 
SELECT count(DISTINCT order_id) AS total_orders
FROM staging.orders
WHERE order_status NOT IN('unavailable', 'canceled');

-- Item revenue and freight cost 
SELECT SUM(price),
	   SUM(freight_value)
FROM staging.order_items;

--AVERAGE ORDER VALUE 
with order_value AS (
	SELECT order_id,SUM(price) AS item_revenue 
	FROM staging.order_items
	GROUP BY order_id 
),
eligible_order AS (
	SELECT order_id
	FROM staging.orders
	WHERE order_status NOT IN('unavailable', 'canceled')
) 
	SELECT SUM(v.item_revenue)/
		NULLIF(COUNT(DISTINCT e.order_id),0) AS item_aov
	FROM order_value v
	join eligible_order e USING(order_id);

--ON TIME DELIVERY RATE 
WITH delivered AS(
	SELECT order_id,
	       order_estimated_delivery_date,
	       order_delivered_customer_date
	FROM staging.orders	
	WHERE order_status = 'delivered'
	AND order_delivered_customer_date IS NOT NULL
	AND order_estimated_delivery_date IS NOT NULL
)
SELECT COUNT(*)AS eligiblie_delivered_orders,
	   COUNT(*) FILTER(
	   WHERE order_delivered_customer_date<=
			 order_estimated_delivery_date
			 )AS on_time_delivery,
	   ROUND(
	   count(*) FILTER(
			WHERE order_delivered_customer_date<= 
			order_estimated_delivery_date
	)::numeric/ NULLIF(COUNT(*),0)*100,2) AS on_time_rate
FROM delivered;

--3.5 Repeat Customer Rate 
WITH customer_order AS(
SELECT c.customer_unique_id,
	   COUNT(DISTINCT o.order_id) AS order_count
FROM staging.customers c
	JOIN staging.orders o USING(customer_id)
WHERE c.customer_unique_id IS NOT NULL
  AND order_status NOT IN('unavailable', 'canceled')
  GROUP BY customer_unique_id
)
SELECT 
	COUNT(*) AS eligible_orders,
	COUNT(*) FILTER(WHERE order_count >1) AS repeat_customers,
	ROUND(
	COUNT(*) FILTER(WHERE order_count>1)::numeric(12,2) /
	NULLIF(COUNT(*),0)*100,2) AS repeat_customer_rate
FROM customer_order;
	
--3.6 Delivery group review score 
WITH flagged_orders AS(
SELECT 
	o.order_id,
	r.review_score,
CASE 
	WHEN o.order_delivered_customer_date<=o.order_estimated_delivery_date THEN 'early_delivery'
	ELSE 'late'
END AS Delivery_group
FROM staging.orders o 
LEFT JOIN staging.order_reviews r USING(order_id)
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND r.review_score IS NOT NULL
)
SELECT Delivery_group,
	   COUNT(*) AS sample_size,
	   COUNT(review_score) AS total_score,
	   ROUND(AVG(review_score),0) AS review_score 
FROM flagged_orders
GROUP BY Delivery_group
ORDER BY delivery_group DESC;

--3.7SELECT ASSOCIATED DELIVERED ORDERS 
WITH order_seller_count AS(
SELECT 
	order_id,
	COUNT(DISTINCT seller_id) AS total_seller_on_order
FROM staging.order_items
GROUP BY order_id
ORDER BY total_seller_on_order desc
),
seller_deliveries AS (
SELECT 
	i.seller_id,
	i.order_id,
	s.total_seller_on_order
FROM staging.order_items i
INNER JOIN staging.orders o USING(order_id)
INNER JOIN order_seller_count s USING(order_id)
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
)
SELECT 
	seller_id,
	COUNT(DISTINCT order_id) AS seller_associated_delivered_orders,
	COUNT(DISTINCT CASE WHEN total_seller_on_order>1 THEN order_id END) AS shared_multi_seller_orders,
	ROUND(
		COUNT(DISTINCT CASE WHEN total_seller_on_order>1 THEN order_id END)::NUMERIC
		/NULLIF(COUNT(DISTINCT order_id),0)*100,2
	) AS percentage_compromised_delivery_date
FROM seller_deliveries 
GROUP BY seller_id
ORDER BY seller_associated_delivered_orders;


SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'orders'

select *FROM staging.orders;
select * from staging.order_items;
select * from staging.sellers;
	