-- 07 Answer business questions
-- Revenue definition used in this file:
-- Item revenue = SUM(order_items.price), excluding canceled and unavailable orders.
-- Freight is not included in item revenue and can be reported separately.

-- 1. Monthly eligible orders and item revenue.
SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::date AS month_start,
    COUNT(DISTINCT o.order_id) AS order_count,
    COALESCE(SUM(v.item_revenue), 0) AS item_revenue
FROM staging.orders AS o
LEFT JOIN analytics.order_value AS v USING (order_id)
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY 1
ORDER BY 1;

-- 2. Item revenue by product category, using the same order eligibility filter.
SELECT
    COALESCE(t.product_category_name_english,
             p.product_category_name,
             '(unknown)') AS category,
    SUM(oi.price) AS item_revenue,
    SUM(oi.freight_value) AS freight_revenue,
    COUNT(DISTINCT oi.order_id) AS order_count
FROM staging.order_items AS oi
JOIN staging.orders AS o USING (order_id)
LEFT JOIN staging.products AS p USING (product_id)
LEFT JOIN staging.category_translation AS t USING (product_category_name)
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY 1
ORDER BY item_revenue DESC;

-- 3. Item revenue by customer state, with the same eligibility filter.
SELECT
    c.customer_state,
    SUM(v.item_revenue) AS item_revenue,
    COUNT(DISTINCT o.order_id) AS order_count
FROM staging.orders AS o
JOIN staging.customers AS c USING (customer_id)
LEFT JOIN analytics.order_value AS v USING (order_id)
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY c.customer_state
ORDER BY item_revenue DESC;

-- 4. Category concentration / Pareto analysis.
-- Uses the same eligible-order and item-revenue definition as query 2.
WITH category_revenue AS (
    SELECT
        COALESCE(t.product_category_name_english,
                 p.product_category_name,
                 '(unknown)') AS category,
        SUM(i.price) AS item_revenue
    FROM staging.order_items AS i
    JOIN staging.orders AS o USING (order_id)
    LEFT JOIN staging.products AS p USING (product_id)
    LEFT JOIN staging.category_translation AS t USING (product_category_name)
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY 1
),
ranked AS (
    SELECT
        category,
        item_revenue,
        SUM(item_revenue) OVER (
            ORDER BY item_revenue DESC, category
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_revenue,
        SUM(item_revenue) OVER () AS total_revenue
    FROM category_revenue
)
SELECT
    category,
    item_revenue,
    ROUND(item_revenue / NULLIF(total_revenue, 0) * 100, 2) AS revenue_share_pct,
    ROUND(cumulative_revenue / NULLIF(total_revenue, 0) * 100, 2) AS cumulative_share_pct
FROM ranked
ORDER BY item_revenue DESC, category;

-- 5. Delivery delay and review score.
-- delay_days is positive when delivered after estimate, zero/on-time when equal,
-- and negative when delivered earlier than estimated.
WITH deliveries AS (
    SELECT
        order_id,
        EXTRACT(EPOCH FROM (
            order_delivered_customer_date - order_estimated_delivery_date
        )) / 86400.0 AS delay_days
    FROM staging.orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL
),
reviews AS (
    SELECT
        order_id,
        AVG(review_score::numeric) AS avg_review_score
    FROM staging.order_reviews
    WHERE review_score BETWEEN 1 AND 5
    GROUP BY order_id
)
SELECT
    CASE WHEN d.delay_days > 0 THEN 'late' ELSE 'on_time_or_early' END AS delivery_group,
    COUNT(*) AS reviewed_order_count,
    ROUND(AVG(r.avg_review_score), 2) AS avg_review_score
FROM deliveries AS d
JOIN reviews AS r USING (order_id)
GROUP BY 1
ORDER BY 1;

-- 6. Seller delivery performance.
-- Deduplicate to one row per seller/order before averaging, so multi-item orders
-- do not give that seller extra weight. This is an order-level delivery outcome;
-- it does not prove the seller personally caused a delay.
WITH seller_orders AS (
    SELECT DISTINCT
        i.seller_id,
        o.order_id,
        CASE
            WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date
                THEN 1.0
            ELSE 0.0
        END AS on_time_flag
    FROM staging.orders AS o
    JOIN staging.order_items AS i USING (order_id)
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)
SELECT
    seller_id,
    COUNT(*) AS delivered_seller_orders,
    ROUND(AVG(on_time_flag) * 100, 2) AS on_time_rate_pct
FROM seller_orders
GROUP BY seller_id
ORDER BY on_time_rate_pct DESC, seller_id;

-- 7. Repeat customers.
-- Grain: one row per customer_unique_id, counting eligible distinct orders.
WITH eligible_orders AS (
    SELECT DISTINCT
        c.customer_unique_id,
        o.order_id
    FROM staging.customers AS c
    JOIN staging.orders AS o USING (customer_id)
    WHERE o.order_status NOT IN ('unavailable', 'canceled')
      AND NULLIF(c.customer_unique_id, '') IS NOT NULL
),
customer_order_counts AS (
    SELECT
        customer_unique_id,
        COUNT(DISTINCT order_id) AS order_count
    FROM eligible_orders
    GROUP BY customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE order_count > 1) AS repeat_customers,
    ROUND(
        COUNT(*) FILTER (WHERE order_count > 1)::numeric
        / NULLIF(COUNT(*), 0) * 100,
        2
    ) AS repeat_customer_rate_pct
FROM customer_order_counts;
