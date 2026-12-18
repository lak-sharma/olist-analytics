-- 06 Build analytical views
CREATE SCHEMA IF NOT EXISTS analytics;

-- 1. Item-level facts aggregated to one row per order.
CREATE OR REPLACE VIEW analytics.order_value AS
SELECT
    order_id,
    SUM(price) AS item_revenue,
    SUM(freight_value) AS freight_charges,
    COUNT(*) AS item_lines
FROM staging.order_items
GROUP BY order_id;

-- 2. Payment facts aggregated to one row per order.
CREATE OR REPLACE VIEW analytics.payment_by_order AS
SELECT
    order_id,
    SUM(payment_value) AS payment_value
FROM staging.order_payments
GROUP BY order_id;

-- 3. One row per order. Item and payment tables are pre-aggregated to avoid fan-out.
CREATE OR REPLACE VIEW analytics.order_analysis AS
SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    c.customer_state,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_estimated_delivery_date,
    o.order_delivered_customer_date,
    v.item_revenue,
    v.freight_charges,
    p.payment_value,
    CASE
        WHEN o.order_delivered_customer_date IS NULL
          OR o.order_estimated_delivery_date IS NULL THEN NULL
        WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date THEN TRUE
        ELSE FALSE
    END AS delivered_on_time
FROM staging.orders AS o
LEFT JOIN staging.customers AS c USING (customer_id)
LEFT JOIN analytics.order_value AS v USING (order_id)
LEFT JOIN analytics.payment_by_order AS p USING (order_id);

-- 4. Product category dimension with English translation where available.
CREATE OR REPLACE VIEW analytics.dim_products AS
SELECT
    p.product_id,
    p.product_category_name,
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category_name
FROM staging.products AS p
LEFT JOIN staging.category_translation AS t USING (product_category_name);

-- 5. Order item detail view.
CREATE OR REPLACE VIEW analytics.dim_order_items AS
SELECT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
FROM staging.order_items;

-- 6. Review metrics. review_count is the number of valid review records, not a score.
CREATE OR REPLACE VIEW analytics.order_review AS
SELECT
    order_id,
    ROUND(AVG(review_score::numeric), 2) AS avg_review_score,
    COUNT(*) AS review_count
FROM staging.order_reviews
WHERE review_score BETWEEN 1 AND 5
  AND order_id IS NOT NULL
GROUP BY order_id;

-- 7. Customer order count uses the same eligible-order definition as SQL 07:
-- canceled and unavailable orders are excluded.
CREATE OR REPLACE VIEW analytics.customer_order_summary AS
SELECT
    customer_unique_id,
    COUNT(DISTINCT order_id) AS eligible_order_count
FROM analytics.order_analysis
WHERE order_status NOT IN ('canceled', 'unavailable')
  AND customer_unique_id IS NOT NULL
  AND customer_unique_id <> ''
GROUP BY customer_unique_id;

-- Validation 1: order_analysis should have one row per staging order.
SELECT
    COUNT(*) AS analysis_rows,
    COUNT(DISTINCT order_id) AS distinct_orders
FROM analytics.order_analysis;

-- Validation 2: total item revenue in the order-level view should equal staging item revenue.
SELECT SUM(item_revenue) AS analytical_item_revenue
FROM analytics.order_analysis;
SELECT SUM(price) AS staging_item_revenue
FROM staging.order_items;

-- Validation 3: total payments in the order-level view should equal staging payment total.
SELECT SUM(payment_value) AS analytical_payment_total
FROM analytics.order_analysis;
SELECT SUM(payment_value) AS staging_payment_total
FROM staging.order_payments;
