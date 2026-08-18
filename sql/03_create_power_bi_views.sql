-- Analytics-ready PostgreSQL views for Power BI.
-- The three fact views have different grains; do not join them to one another
-- in Power BI. Connect each fact to the shared date and state dimensions.

SET search_path TO olist, public;

CREATE OR REPLACE VIEW vw_order_fulfillment AS
WITH item_totals AS (
    SELECT
        order_id,
        COUNT(*) AS item_rows,
        SUM(price) AS sales_value,
        SUM(freight_value) AS freight_value
    FROM order_items
    GROUP BY order_id
)
SELECT
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_purchase_timestamp::date AS purchase_date,
    DATE_TRUNC('month', o.order_purchase_timestamp)::date AS purchase_month,
    TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM') AS year_month,
    c.customer_city,
    c.customer_state,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
         AND o.order_estimated_delivery_date IS NOT NULL
        THEN 1 ELSE 0
    END AS eligible_delivery,
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
         AND o.order_estimated_delivery_date IS NOT NULL
        THEN (o.order_delivered_customer_date <= o.order_estimated_delivery_date)::integer
        ELSE NULL
    END AS on_time_flag,
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
        THEN EXTRACT(EPOCH FROM (
            o.order_delivered_customer_date - o.order_purchase_timestamp
        )) / 86400.0
        ELSE NULL
    END AS lead_time_days,
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
         AND o.order_estimated_delivery_date IS NOT NULL
        THEN GREATEST(
            EXTRACT(EPOCH FROM (
                o.order_delivered_customer_date - o.order_estimated_delivery_date
            )) / 86400.0,
            0
        )
        ELSE NULL
    END AS delay_days,
    COALESCE(it.item_rows, 0) AS item_rows,
    COALESCE(it.sales_value, 0) AS sales_value,
    COALESCE(it.freight_value, 0) AS freight_value
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
LEFT JOIN item_totals it ON it.order_id = o.order_id;

CREATE OR REPLACE VIEW vw_category_delivery AS
SELECT
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp::date AS purchase_date,
    DATE_TRUNC('month', o.order_purchase_timestamp)::date AS purchase_month,
    c.customer_state,
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'unknown'
    ) AS product_category,
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
         AND o.order_estimated_delivery_date IS NOT NULL
        THEN 1 ELSE 0
    END AS eligible_delivery,
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
         AND o.order_estimated_delivery_date IS NOT NULL
        THEN (o.order_delivered_customer_date <= o.order_estimated_delivery_date)::integer
        ELSE NULL
    END AS on_time_flag,
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
        THEN EXTRACT(EPOCH FROM (
            o.order_delivered_customer_date - o.order_purchase_timestamp
        )) / 86400.0
        ELSE NULL
    END AS lead_time_days,
    SUM(oi.price) AS sales_value,
    SUM(oi.freight_value) AS freight_value
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN category_translation ct
    ON ct.product_category_name = p.product_category_name
LEFT JOIN customers c ON c.customer_id = o.customer_id
GROUP BY
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    c.customer_state,
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'unknown'
    );

CREATE OR REPLACE VIEW vw_seller_fulfillment AS
SELECT
    oi.seller_id,
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp::date AS purchase_date,
    DATE_TRUNC('month', o.order_purchase_timestamp)::date AS purchase_month,
    c.customer_state,
    s.seller_city,
    s.seller_state,
    COUNT(*) AS item_rows,
    SUM(oi.price) AS sales_value,
    SUM(oi.freight_value) AS freight_value,
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_carrier_date IS NOT NULL
         AND COUNT(*) FILTER (WHERE oi.shipping_limit_date IS NULL) = 0
        THEN 1 ELSE 0
    END AS eligible_dispatch,
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_carrier_date IS NOT NULL
         AND COUNT(*) FILTER (WHERE oi.shipping_limit_date IS NULL) = 0
        THEN BOOL_AND(
            o.order_delivered_carrier_date <= oi.shipping_limit_date
        )::integer
        ELSE NULL
    END AS dispatch_on_time_flag,
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
         AND o.order_estimated_delivery_date IS NOT NULL
        THEN (o.order_delivered_customer_date <= o.order_estimated_delivery_date)::integer
        ELSE NULL
    END AS customer_on_time_flag,
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
        THEN EXTRACT(EPOCH FROM (
            o.order_delivered_customer_date - o.order_purchase_timestamp
        )) / 86400.0
        ELSE NULL
    END AS lead_time_days
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN sellers s ON s.seller_id = oi.seller_id
LEFT JOIN customers c ON c.customer_id = o.customer_id
GROUP BY
    oi.seller_id,
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    c.customer_state,
    s.seller_city,
    s.seller_state;

CREATE OR REPLACE VIEW vw_dim_date AS
SELECT
    d::date AS date,
    EXTRACT(YEAR FROM d)::integer AS year,
    EXTRACT(MONTH FROM d)::integer AS month_number,
    TO_CHAR(d, 'Mon') AS month_name,
    DATE_TRUNC('month', d)::date AS month_start,
    TO_CHAR(d, 'YYYY-MM') AS year_month,
    (EXTRACT(YEAR FROM d)::integer * 100
        + EXTRACT(MONTH FROM d)::integer) AS year_month_sort
FROM GENERATE_SERIES(
    (SELECT MIN(order_purchase_timestamp)::date FROM orders),
    (SELECT MAX(order_purchase_timestamp)::date FROM orders),
    INTERVAL '1 day'
) AS d;

CREATE OR REPLACE VIEW vw_dim_customer_state AS
SELECT DISTINCT customer_state
FROM customers
WHERE customer_state IS NOT NULL;

