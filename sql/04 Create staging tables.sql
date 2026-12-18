-- 04 Create staging tables
-- Rebuilds the project's staging tables from raw data.
-- IMPORTANT: This script drops and recreates project analytics views and staging tables.
-- Run only after confirming the target database is the intended Olist database.
-- It is wrapped in a transaction: if a statement fails, issue ROLLBACK (or let the
-- client roll back the open transaction) rather than committing a partial rebuild.

BEGIN;

CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS analytics;

-- Remove project views first because they depend on staging tables/views.
-- Drop dependent views before the views they use.
DROP VIEW IF EXISTS analytics.customer_order_summary;
DROP VIEW IF EXISTS analytics.order_review;
DROP VIEW IF EXISTS analytics.order_analysis;
DROP VIEW IF EXISTS analytics.dim_order_items;
DROP VIEW IF EXISTS analytics.dim_products;
DROP VIEW IF EXISTS analytics.payment_by_order;
DROP VIEW IF EXISTS analytics.order_value;

-- Drop child tables before parent tables to respect foreign-key dependencies.
DROP TABLE IF EXISTS staging.order_reviews;
DROP TABLE IF EXISTS staging.order_payments;
DROP TABLE IF EXISTS staging.order_items;
DROP TABLE IF EXISTS staging.orders;
DROP TABLE IF EXISTS staging.products;
DROP TABLE IF EXISTS staging.sellers;
DROP TABLE IF EXISTS staging.customers;
DROP TABLE IF EXISTS staging.category_translation;

-- 1. Orders
CREATE TABLE staging.orders AS
SELECT
    NULLIF(order_id, '') AS order_id,
    NULLIF(customer_id, '') AS customer_id,
    NULLIF(order_status, '') AS order_status,
    NULLIF(order_purchase_timestamp, '')::timestamp AS order_purchase_timestamp,
    NULLIF(order_approved_at, '')::timestamp AS order_approved_at,
    NULLIF(order_delivered_carrier_date, '')::timestamp AS order_delivered_carrier_date,
    NULLIF(order_delivered_customer_date, '')::timestamp AS order_delivered_customer_date,
    NULLIF(order_estimated_delivery_date, '')::timestamp AS order_estimated_delivery_date
FROM raw.orders;
ALTER TABLE staging.orders
    ADD CONSTRAINT pk_staging_orders PRIMARY KEY (order_id);

-- 2. Customers
CREATE TABLE staging.customers AS
SELECT
    NULLIF(customer_id, '') AS customer_id,
    NULLIF(customer_unique_id, '') AS customer_unique_id,
    NULLIF(customer_zip_code_prefix, '') AS customer_zip_code_prefix,
    NULLIF(customer_city, '') AS customer_city,
    NULLIF(customer_state, '') AS customer_state
FROM raw.customers;
ALTER TABLE staging.customers
    ADD CONSTRAINT pk_staging_customers PRIMARY KEY (customer_id);

-- 3. Products
-- Keep the source spelling of product_name_lenght and product_description_lenght
-- to avoid breaking any existing downstream references to those source columns.
CREATE TABLE staging.products AS
SELECT
    NULLIF(product_id, '') AS product_id,
    NULLIF(product_category_name, '') AS product_category_name,
    NULLIF(product_name_lenght, '')::integer AS product_name_lenght,
    NULLIF(product_description_lenght, '')::integer AS product_description_lenght,
    NULLIF(product_photos_qty, '')::integer AS product_photos_qty,
    NULLIF(product_weight_g, '')::numeric AS product_weight_g,
    NULLIF(product_length_cm, '')::numeric AS product_length_cm,
    NULLIF(product_height_cm, '')::numeric AS product_height_cm,
    NULLIF(product_width_cm, '')::numeric AS product_width_cm
FROM raw.products;
ALTER TABLE staging.products
    ADD CONSTRAINT pk_staging_products PRIMARY KEY (product_id);

-- 4. Sellers
CREATE TABLE staging.sellers AS
SELECT
    NULLIF(seller_id, '') AS seller_id,
    NULLIF(seller_zip_code_prefix, '') AS seller_zip_code_prefix,
    NULLIF(seller_city, '') AS seller_city,
    NULLIF(seller_state, '') AS seller_state
FROM raw.sellers;
ALTER TABLE staging.sellers
    ADD CONSTRAINT pk_staging_sellers PRIMARY KEY (seller_id);

-- 5. Order items. Grain: one row per order_id + order_item_id.
CREATE TABLE staging.order_items AS
SELECT
    NULLIF(order_id, '') AS order_id,
    NULLIF(order_item_id, '')::integer AS order_item_id,
    NULLIF(product_id, '') AS product_id,
    NULLIF(seller_id, '') AS seller_id,
    NULLIF(shipping_limit_date, '')::timestamp AS shipping_limit_date,
    NULLIF(price, '')::numeric(12,2) AS price,
    NULLIF(freight_value, '')::numeric(12,2) AS freight_value
FROM raw.order_items;
ALTER TABLE staging.order_items
    ADD CONSTRAINT pk_staging_order_items PRIMARY KEY (order_id, order_item_id);

-- 6. Order payments. Grain: one row per order_id + payment_sequential.
CREATE TABLE staging.order_payments AS
SELECT
    NULLIF(order_id, '') AS order_id,
    NULLIF(payment_sequential, '')::integer AS payment_sequential,
    NULLIF(payment_type, '') AS payment_type,
    NULLIF(payment_installments, '')::integer AS payment_installments,
    NULLIF(payment_value, '')::numeric(12,2) AS payment_value
FROM raw.order_payments;
ALTER TABLE staging.order_payments
    ADD CONSTRAINT pk_staging_order_payments PRIMARY KEY (order_id, payment_sequential);

-- 7. Order reviews. review_id uniqueness is checked below before any key is added.
CREATE TABLE staging.order_reviews AS
SELECT
    NULLIF(review_id, '') AS review_id,
    NULLIF(order_id, '') AS order_id,
    NULLIF(review_score, '')::integer AS review_score,
    NULLIF(review_comment_title, '') AS review_comment_title,
    NULLIF(review_comment_message, '') AS review_comment_message,
    NULLIF(review_creation_date, '')::timestamp AS review_creation_date,
    NULLIF(review_answer_timestamp, '')::timestamp AS review_answer_timestamp
FROM raw.order_reviews;

-- 8. Category translation. Grain: one row per Portuguese category name.
CREATE TABLE staging.category_translation AS
SELECT
    NULLIF(product_category_name, '') AS product_category_name,
    NULLIF(product_category_name_english, '') AS product_category_name_english
FROM raw.category_translation;
ALTER TABLE staging.category_translation
    ADD CONSTRAINT pk_staging_category_translation PRIMARY KEY (product_category_name);

-- Foreign keys are added only after all referenced tables have been created.
ALTER TABLE staging.order_items
    ADD CONSTRAINT fk_order_items_orders
    FOREIGN KEY (order_id) REFERENCES staging.orders(order_id);
ALTER TABLE staging.order_items
    ADD CONSTRAINT fk_order_items_products
    FOREIGN KEY (product_id) REFERENCES staging.products(product_id);
ALTER TABLE staging.order_items
    ADD CONSTRAINT fk_order_items_sellers
    FOREIGN KEY (seller_id) REFERENCES staging.sellers(seller_id);
ALTER TABLE staging.orders
    ADD CONSTRAINT fk_orders_customers
    FOREIGN KEY (customer_id) REFERENCES staging.customers(customer_id);
ALTER TABLE staging.order_payments
    ADD CONSTRAINT fk_order_payments_orders
    FOREIGN KEY (order_id) REFERENCES staging.orders(order_id);
ALTER TABLE staging.order_reviews
    ADD CONSTRAINT fk_order_reviews_orders
    FOREIGN KEY (order_id) REFERENCES staging.orders(order_id);

-- Validation outputs. Review_id is intentionally not made a primary key until
-- the uniqueness query below has been checked against the actual dataset.
SELECT 'orders' AS table_name, (SELECT COUNT(*) FROM raw.orders) AS raw_rows,
       (SELECT COUNT(*) FROM staging.orders) AS staging_rows
UNION ALL SELECT 'order_items', (SELECT COUNT(*) FROM raw.order_items), (SELECT COUNT(*) FROM staging.order_items)
UNION ALL SELECT 'order_payments', (SELECT COUNT(*) FROM raw.order_payments), (SELECT COUNT(*) FROM staging.order_payments)
UNION ALL SELECT 'order_reviews', (SELECT COUNT(*) FROM raw.order_reviews), (SELECT COUNT(*) FROM staging.order_reviews)
UNION ALL SELECT 'customers', (SELECT COUNT(*) FROM raw.customers), (SELECT COUNT(*) FROM staging.customers)
UNION ALL SELECT 'sellers', (SELECT COUNT(*) FROM raw.sellers), (SELECT COUNT(*) FROM staging.sellers)
UNION ALL SELECT 'products', (SELECT COUNT(*) FROM raw.products), (SELECT COUNT(*) FROM staging.products)
UNION ALL SELECT 'category_translation', (SELECT COUNT(*) FROM raw.category_translation), (SELECT COUNT(*) FROM staging.category_translation)
ORDER BY table_name;

SELECT order_status, COUNT(*) AS order_count
FROM staging.orders
GROUP BY order_status
ORDER BY order_count DESC;

SELECT COUNT(*) AS invalid_review_score
FROM staging.order_reviews
WHERE review_score IS NOT NULL
  AND review_score NOT BETWEEN 1 AND 5;

SELECT
    order_status,
    COUNT(*) AS order_count,
    COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS missing_actual_delivery_date
FROM staging.orders
GROUP BY order_status
ORDER BY order_status;

-- If this returns any rows, review_id is not unique (or is missing).
SELECT review_id, COUNT(*) AS occurrences
FROM staging.order_reviews
GROUP BY review_id
HAVING review_id IS NULL OR COUNT(*) > 1
ORDER BY occurrences DESC;

-- Geolocation is intentionally not transformed in this project version:
-- it contains over one million rows and is not currently used by the analytics views.
-- Add a dedicated staging.geolocation table only if you build geographic mapping analysis.

COMMIT;
