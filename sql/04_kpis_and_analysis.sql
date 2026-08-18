-- Reproducible KPI and diagnostic queries.
-- Percentages are returned on a 0-100 scale for easy reading.

SET search_path TO olist, public;

-- A. Four headline KPIs ------------------------------------------------------
SELECT
    ROUND(
        100.0 * SUM(on_time_flag)
        / NULLIF(COUNT(*) FILTER (WHERE eligible_delivery = 1), 0),
        2
    ) AS on_time_delivery_rate_pct,
    ROUND(
        (AVG(lead_time_days) FILTER (WHERE eligible_delivery = 1))::numeric,
        2
    ) AS average_delivery_lead_time_days,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE order_status = 'canceled')
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct,
    ROUND(
        100.0 * SUM(freight_value) FILTER (WHERE order_status = 'delivered')
        / NULLIF(SUM(sales_value) FILTER (WHERE order_status = 'delivered'), 0),
        2
    ) AS freight_to_sales_ratio_pct
FROM vw_order_fulfillment;

-- B. Monthly fulfillment trend ---------------------------------------------
-- The 2017-01 to 2018-08 range avoids very small boundary-month samples.
SELECT
    purchase_month,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE order_status = 'delivered') AS delivered_orders,
    COUNT(*) FILTER (WHERE eligible_delivery = 1 AND on_time_flag = 0) AS late_orders,
    ROUND(
        100.0 * SUM(on_time_flag)
        / NULLIF(COUNT(*) FILTER (WHERE eligible_delivery = 1), 0),
        2
    ) AS on_time_delivery_rate_pct,
    ROUND(
        (AVG(lead_time_days) FILTER (WHERE eligible_delivery = 1))::numeric,
        2
    ) AS average_lead_time_days,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE order_status = 'canceled')
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct
FROM vw_order_fulfillment
WHERE purchase_month BETWEEN DATE '2017-01-01' AND DATE '2018-08-01'
GROUP BY purchase_month
ORDER BY purchase_month;

-- C. Customer-region delay rate --------------------------------------------
-- A 500-order threshold keeps very small states from dominating the ranking.
SELECT
    customer_state,
    COUNT(*) FILTER (WHERE eligible_delivery = 1) AS eligible_delivered_orders,
    COUNT(*) FILTER (WHERE eligible_delivery = 1 AND on_time_flag = 0) AS late_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE eligible_delivery = 1 AND on_time_flag = 0)
        / NULLIF(COUNT(*) FILTER (WHERE eligible_delivery = 1), 0),
        2
    ) AS delay_rate_pct,
    ROUND(
        (AVG(lead_time_days) FILTER (WHERE eligible_delivery = 1))::numeric,
        2
    ) AS average_lead_time_days
FROM vw_order_fulfillment
GROUP BY customer_state
HAVING COUNT(*) FILTER (WHERE eligible_delivery = 1) >= 500
ORDER BY delay_rate_pct DESC;

-- D. Product-category delivery duration ------------------------------------
-- The view is at order-category grain, so multi-quantity line items do not
-- overweight the average lead time.
SELECT
    product_category,
    COUNT(*) FILTER (WHERE eligible_delivery = 1) AS eligible_delivered_orders,
    ROUND(
        (AVG(lead_time_days) FILTER (WHERE eligible_delivery = 1))::numeric,
        2
    ) AS average_lead_time_days,
    ROUND(
        (PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY lead_time_days)
        FILTER (WHERE eligible_delivery = 1))::numeric,
        2
    ) AS median_lead_time_days
FROM vw_category_delivery
GROUP BY product_category
HAVING COUNT(*) FILTER (WHERE eligible_delivery = 1) >= 500
ORDER BY average_lead_time_days DESC;

-- E. Seller fulfillment ranking --------------------------------------------
-- Dispatch performance is more seller-controllable than final-mile delivery.
-- One record represents one seller-order combination.
WITH seller_summary AS (
    SELECT
        seller_id,
        COUNT(*) FILTER (WHERE eligible_dispatch = 1) AS eligible_orders,
        AVG(dispatch_on_time_flag) FILTER (WHERE eligible_dispatch = 1) AS dispatch_rate,
        AVG(customer_on_time_flag) FILTER (WHERE customer_on_time_flag IS NOT NULL) AS customer_rate,
        AVG(lead_time_days) FILTER (WHERE lead_time_days IS NOT NULL) AS avg_lead_days,
        SUM(sales_value) FILTER (WHERE order_status = 'delivered') AS delivered_sales
    FROM vw_seller_fulfillment
    GROUP BY seller_id
), ranked AS (
    SELECT
        DENSE_RANK() OVER (ORDER BY dispatch_rate DESC) AS seller_rank,
        DENSE_RANK() OVER (ORDER BY dispatch_rate ASC) AS seller_risk_rank,
        *
    FROM seller_summary
    WHERE eligible_orders >= 100
)
SELECT
    seller_rank,
    seller_risk_rank,
    seller_id,
    eligible_orders,
    ROUND(100.0 * dispatch_rate, 2) AS dispatch_on_time_rate_pct,
    ROUND(100.0 * customer_rate, 2) AS customer_on_time_rate_pct,
    ROUND(avg_lead_days::numeric, 2) AS average_lead_time_days,
    ROUND(delivered_sales, 2) AS delivered_sales
FROM ranked
ORDER BY seller_rank, customer_on_time_rate_pct DESC, eligible_orders DESC;
