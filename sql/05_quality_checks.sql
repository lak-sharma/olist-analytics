-- 1) Candidate order key uniqueness)
SELECT order_id,COUNT(*) AS n
FROM staging.orders
GROUP BY order_id
HAVING order_id IS NULL OR COUNT(*)>1;

-- 2) Required order fields
SELECT COUNT(*) AS missing_order_id
FROM staging.orders
WHERE order_id IS NULL OR order_id = '';

--3)Review score range
SELECT COUNT(*) AS invalid_review_score 
FROM staging.order_reviews
WHERE review_score IS NOT NULL 
AND review_score NOT BETWEEN 1 AND 5;

-- 4) Orphan order items
SELECT COUNT(*) AS orphan_order_items
FROM staging.order_items AS i
LEFT JOIN staging.order_items o USING(order_id)
WHERE o.order_id IS NULL;

-- 5) Negative prices or freight: investigate, do not auto-delete
SELECT *
FROM staging.order_items
WHERE price<0 OR freight_value<0;

-- 6) Delivery chronology: investigate impossible ordering
SELECT order_id,
	   order_purchase_timestamp,
	   order_delivered_customer_date,
	   order_estimated_delivery_date
FROM staging.orders
WHERE order_delivered_customer_date < order_purchase_timestamp
	or order_estimated_delivery_date < order_purchase_timestamp;

-- 7) Checking item_revenue, freight and payment_value 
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

