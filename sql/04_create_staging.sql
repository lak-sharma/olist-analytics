--Creating staging schema 
CREATE SCHEMA IF NOT EXISTS staging;

--Transforming data raw to staging phase 
DROP TABLE IF EXISTS staging.orders; 
CREATE TABLE staging.orders AS 
SELECT 
	NULLIF(order_id, '') AS order_id,
	NULLIF(customer_id, '') AS customer_id,
	NULLIF(order_status, '') AS order_status,
	NULLIF(order_purchase_timestamp, '')::timestamp AS order_purchase_timestamp,
	NULLIF(order_approved_at, '')::timestamp AS order_approved_at,
	NULLIF(order_delivered_carrier_date, '')::timestamp AS  order_delivered_carrier_date,
	NULLIF(order_delivered_customer_date, '')::timestamp AS order_delivered_customer_date,
	NULLIF(order_estimated_delivery_date, '')::timestamp AS order_estimated_delivery_date
FROM raw.orders;

--Transforming raw order_items into staging_order_items  103886
DROP TABLE IF EXISTS staging.order_items;
CREATE TABLE staging.order_items AS
SELECT
	NULLIF(order_id,'') AS order_id,
	NULLIF(order_item_id, '')::integer AS order_item_id,
	NULLIF(product_id, '') AS product_id,
	NULLIF(seller_id, '') AS seller_id,
	NULLIF(shipping_limit_date, '')::timestamp AS shipping_limit_date,
	NULLIF(price,'')::numeric(12,2) AS price,
	NULLIF(freight_value,'')::numeric(12,2) AS freight_value
FROM raw.order_items;

--Transforming raw.order_payment into staging.order_payment
DROP TABLE IF EXISTS staging.order_payments;
CREATE TABLE staging.order_payments AS 
SELECT 
	NULLIF(order_id,'') AS order_id,
	NULLIF(payment_sequential,'')::integer AS payment_sequential,
	NULLIF(payment_type,'') AS payment_type,
	NULLIF(payment_installments,'')::integer AS payment_installments,
	NULLIF(payment_value,'')::numeric(12,2) AS payment_value
FROM raw.order_payments;

--Transforming raw.customers into staging.customers 
DROP TABLE IF EXISTS staging.customers;
CREATE TABLE staging.customers AS 
SELECT 
	NULLIF(customer_id,'') AS customer_id,
	NULLIF(customer_unique_id,'') AS customer_unique_id,
	NULLIF(customer_zip_code_prefix,'') AS customer_zip_code_prefix,
	NULLIF(customer_city,'') AS customer_city,
	NULLIF(customer_state,'') AS customer_state
FROM raw.customers;--99441

--TRANSFORMING RAW.PRODUCTS INTO STAGING.PRODUCTS
DROP TABLE IF EXISTS staging.products;
CREATE TABLE staging.products AS 
SELECT 
	NULLIF(product_id,'') AS product_id,
	NULLIF(product_category_name,'') AS product_category_name,
	NULLIF(product_name_lenght,'')::integer AS product_name_lenght,
	NULLIF(product_description_lenght,'')::integer AS product_description_lenght,
	NULLIF(product_photos_qty,'')::integer AS product_photos_qty,
	NULLIF(product_weight_g,'')::numeric AS product_weight_g,
	NULLIF(product_length_cm,'')::numeric AS product_length_cm,
	NULLIF(product_height_cm,'')::numeric AS product_height_cm,
	NULLIF(product_width_cm,'')::numeric AS product_width_cm
FROM raw.products;--32951

--Transforming the raw.sellers to staging.sellers 
DROP TABLE IF EXISTS staging.sellers;
CREATE TABLE staging.sellers AS 
SELECT 
	NULLIF(seller_id,'') AS seller_id,
	NULLIF(seller_zip_code_prefix,'') AS seller_zip_code_prefix,
	NULLIF(seller_city, '') AS seller_city,
	NULLIF(seller_state,'') AS seller_state
FROM raw.sellers;--3095

--Transforming raw.order_reviews to staging.order_reviews
DROP TABLE IF EXISTS staging.order_reviews;
CREATE TABLE staging.order_reviews AS 
SELECT 
	NULLIF(review_id,'') AS review_id,
	NULLIF(order_id,'') AS order_id,
	NULLIF(review_score,'')::integer AS review_score,
	NULLIF(review_comment_title,'') AS review_comment_title,
	NULLIF(review_comment_message,'') AS review_comment_message,
	NULLIF(review_creation_date,'')::timestamp AS review_creation_date,
	NULLIF(review_answer_timestamp,'')::timestamp AS review_answer_timestamp
FROM raw.order_reviews;--99224

--Tranforming the raw.category_translation into staging.category_translation
DROP TABLE IF EXISTS staging.category_translation;
CREATE TABLE staging.category_translation AS 
SELECT 
	NULLIF(product_category_name,'') AS product_category_name,
	NULLIF(product_category_name_english,'') AS product_category_name_english
FROM raw.category_translation; --71

--Validation stage
SELECT COUNT(*) AS raw_rows FROM raw.orders;
SELECT COUNT(*) AS stagging_rows FROM staging.orders;

SELECT order_status, COUNT(*)
FROM staging.orders
GROUP BY order_status
ORDER BY COUNT(*) DESC;

SELECT COUNT(*) AS invalid_review_score
FROM staging.order_reviews
WHERE review_score IS NOT NULL AND review_score NOT BETWEEN 1 AND 5;

--Delivery status and missing delivery date
SELECT order_status, 
	COUNT(*) AS orders,
	COUNT(*) FILTER(WHERE order_delivered_customer_date IS NULL) AS no_acutal_delivery_date
FROM staging.orders
GROUP BY order_status;


select * from staging.products;
select * from raw.products;


