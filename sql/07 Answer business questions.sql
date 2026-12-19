-- 07 Answer business questions

--1.How many orders and how much eligible item revenue does the business generate?
--Query 1: Total order count and eligible item revenue 
SELECT 
	COUNT(DISTINCT o.order_id) AS total_eligible_orders,
	COALESCE(SUM(v.item_revenue),0) AS total_item_revenue 
FROM staging.orders AS o
LEFT JOIN analytics.order_value AS v USING(order_id)
WHERE o.order_status NOT IN ('canceled','unavailable');

--2. Which product categories and customer states contribute the most item revenue?
--Query1. Item revenue by product category, using the same order eligibility filter.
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

--Query2. Item revenue by customer state, with the same eligibility filter.	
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

--3. How does item revenue change over time?
--Query 1. Yearly eligible orders and item revenue.
--We only have 2016 last three month data
SELECT
    DATE_TRUNC('Month', o.order_purchase_timestamp)::DATE AS month_start,
    COUNT(DISTINCT o.order_id) AS order_count,
    COALESCE(SUM(v.item_revenue), 0) AS item_revenue
FROM staging.orders AS o
LEFT JOIN analytics.order_value AS v USING (order_id)
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY 1
ORDER BY 1;


--4. How many customers place repeat orders?
--Query1 Repeat customers.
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

--5. How reliably are delivered orders received by the estimated delivery date?
--Query1. Overall on_time delivery performance 
SELECT 
	COUNT(*) AS total_delivered_order,

	COUNT(*)FILTER (
	WHERE order_delivered_customer_date <=
			order_estimated_delivery_date
			) AS on_time_orders,
	COUNT(*)FILTER(
			WHERE order_delivered_customer_date
			> order_estimated_delivery_date
	) AS late_orders,
	ROUND(
		COUNT(*) FILTER(
			WHERE order_delivered_customer_date
			<= order_estimated_delivery_date
		)::numeric 
		/NULLIF(COUNT(*),0)*100,
		1
	) AS on_time_delivery_pct
FROM staging.orders	
WHERE order_status = 'delivered'
	AND order_delivered_customer_date IS NOT NULL
	AND order_estimated_delivery_date IS NOT NULL;

--6. How do delivery outcomes relate to customer review scores?
--Query1. Delivery delay and review score.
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
    ROUND(AVG(r.avg_review_score), 1) AS avg_review_score
FROM deliveries AS d
JOIN reviews AS r USING (order_id)
GROUP BY 1
ORDER BY 1;


--7. How do sellers compare on order-level on-time delivery outcomes?
--Query1. Seller delivery performance.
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

--8 How concentrated is item revenue across product categories?
--Category-level Pareto analysis.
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







--9. How much eligible item revenue does each individual product contribute?
--Grain: one row per product_id. This is a product-level ranking, not a category Pareto.
WITH product_revenue AS (
    SELECT
        i.product_id,
        COALESCE(t.product_category_name_english, p.product_category_name, '(unknown)') AS category,
        SUM(i.price) AS item_revenue
    FROM staging.order_items AS i
    JOIN staging.orders AS o USING (order_id)
    LEFT JOIN staging.products AS p USING (product_id)
    LEFT JOIN staging.category_translation AS t USING (product_category_name)
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY i.product_id, t.product_category_name_english, p.product_category_name
), ranked_products AS (
    SELECT
        product_id,
        category,
        item_revenue,
        SUM(item_revenue) OVER (
            ORDER BY item_revenue DESC, product_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_revenue,
        SUM(item_revenue) OVER () AS total_revenue
    FROM product_revenue
)
SELECT
    product_id,
    category,
    item_revenue,
    ROUND(item_revenue / NULLIF(total_revenue, 0) * 100, 2) AS revenue_share_pct,
    ROUND(cumulative_revenue / NULLIF(total_revenue, 0) * 100, 2) AS cumulative_share_pct
FROM ranked_products
ORDER BY item_revenue DESC, product_id;
