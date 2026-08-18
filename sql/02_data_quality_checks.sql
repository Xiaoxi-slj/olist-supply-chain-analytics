-- Run after importing all six CSV files.
-- The result sets cover volume, uniqueness, completeness, validity,
-- consistency, and referential integrity.

SET search_path TO olist, public;

-- 1. Row counts -------------------------------------------------------------
SELECT 'orders' AS table_name, COUNT(*) AS row_count FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation
ORDER BY table_name;

-- 2. Duplicate candidate keys. A clean result returns zero rows per query. ---
SELECT order_id, COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT order_id, order_item_id, COUNT(*) AS duplicate_count
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

SELECT customer_id, COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT seller_id, COUNT(*) AS duplicate_count
FROM sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;

-- 3. Missing-value profile for business-critical order fields. -------------
SELECT
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS null_customer_id,
    COUNT(*) FILTER (WHERE order_status IS NULL) AS null_order_status,
    COUNT(*) FILTER (WHERE order_purchase_timestamp IS NULL) AS null_purchase_ts,
    COUNT(*) FILTER (WHERE order_approved_at IS NULL) AS null_approved_ts,
    COUNT(*) FILTER (WHERE order_delivered_carrier_date IS NULL) AS null_carrier_ts,
    COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS null_customer_delivery_ts,
    COUNT(*) FILTER (WHERE order_estimated_delivery_date IS NULL) AS null_estimated_delivery_ts
FROM orders;

-- Missing delivery timestamps are often valid for canceled, unavailable, or
-- still-open orders. The next query segments nulls by status before judging.
SELECT
    order_status,
    COUNT(*) AS orders,
    COUNT(*) FILTER (WHERE order_approved_at IS NULL) AS null_approved_ts,
    COUNT(*) FILTER (WHERE order_delivered_carrier_date IS NULL) AS null_carrier_ts,
    COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS null_customer_delivery_ts
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- 4. Invalid or unexpected status values. A clean result returns zero rows. --
SELECT order_status, COUNT(*) AS orders
FROM orders
WHERE order_status NOT IN (
    'created', 'approved', 'invoiced', 'processing',
    'shipped', 'delivered', 'unavailable', 'canceled'
)
GROUP BY order_status;

-- 5. Date-sequence anomalies. Review counts; do not delete automatically. ----
SELECT
    'approval_before_purchase' AS check_name,
    COUNT(*) AS affected_rows
FROM orders
WHERE order_approved_at < order_purchase_timestamp

UNION ALL
SELECT
    'carrier_handoff_before_approval',
    COUNT(*)
FROM orders
WHERE order_delivered_carrier_date < order_approved_at

UNION ALL
SELECT
    'customer_delivery_before_carrier_handoff',
    COUNT(*)
FROM orders
WHERE order_delivered_customer_date < order_delivered_carrier_date

UNION ALL
SELECT
    'estimated_delivery_before_purchase',
    COUNT(*)
FROM orders
WHERE order_estimated_delivery_date < order_purchase_timestamp

UNION ALL
SELECT
    'delivered_status_without_customer_delivery_date',
    COUNT(*)
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL

UNION ALL
SELECT
    'non_delivered_status_with_customer_delivery_date',
    COUNT(*)
FROM orders
WHERE order_status <> 'delivered'
  AND order_delivered_customer_date IS NOT NULL
ORDER BY check_name;

-- 6. Negative or missing monetary values. -----------------------------------
SELECT
    COUNT(*) FILTER (WHERE price IS NULL) AS null_price,
    COUNT(*) FILTER (WHERE price < 0) AS negative_price,
    COUNT(*) FILTER (WHERE freight_value IS NULL) AS null_freight,
    COUNT(*) FILTER (WHERE freight_value < 0) AS negative_freight
FROM order_items;

-- 7. Referential-integrity checks. A clean result is zero for every row. -----
SELECT 'orders_without_customer' AS check_name, COUNT(*) AS orphan_rows
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL

UNION ALL
SELECT 'items_without_order', COUNT(*)
FROM order_items oi
LEFT JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_id IS NULL

UNION ALL
SELECT 'items_without_product', COUNT(*)
FROM order_items oi
LEFT JOIN products p ON p.product_id = oi.product_id
WHERE p.product_id IS NULL

UNION ALL
SELECT 'items_without_seller', COUNT(*)
FROM order_items oi
LEFT JOIN sellers s ON s.seller_id = oi.seller_id
WHERE s.seller_id IS NULL
ORDER BY check_name;

-- 8. Inspect the actual anomalous records for documentation. ----------------
SELECT *
FROM orders
WHERE order_delivered_customer_date < order_delivered_carrier_date
ORDER BY order_purchase_timestamp;

