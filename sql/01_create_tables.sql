-- Olist Supply Chain Analytics
-- PostgreSQL raw tables for the six CSV files used in this project.
-- Olist timestamps do not include a timezone, so TIMESTAMP (without time zone)
-- is used deliberately.

CREATE SCHEMA IF NOT EXISTS olist;

CREATE TABLE IF NOT EXISTS olist.customers (
    customer_id                 VARCHAR(32),
    customer_unique_id          VARCHAR(32),
    customer_zip_code_prefix    VARCHAR(5),
    customer_city               TEXT,
    customer_state              VARCHAR(2)
);

CREATE TABLE IF NOT EXISTS olist.sellers (
    seller_id                   VARCHAR(32),
    seller_zip_code_prefix      VARCHAR(5),
    seller_city                 TEXT,
    seller_state                VARCHAR(2)
);

CREATE TABLE IF NOT EXISTS olist.products (
    product_id                  VARCHAR(32),
    product_category_name       TEXT,
    product_name_lenght         INTEGER,
    product_description_lenght  INTEGER,
    product_photos_qty          INTEGER,
    product_weight_g            NUMERIC(12, 2),
    product_length_cm           NUMERIC(12, 2),
    product_height_cm           NUMERIC(12, 2),
    product_width_cm            NUMERIC(12, 2)
);

CREATE TABLE IF NOT EXISTS olist.category_translation (
    product_category_name          TEXT,
    product_category_name_english  TEXT
);

CREATE TABLE IF NOT EXISTS olist.orders (
    order_id                       VARCHAR(32),
    customer_id                    VARCHAR(32),
    order_status                   TEXT,
    order_purchase_timestamp       TIMESTAMP,
    order_approved_at              TIMESTAMP,
    order_delivered_carrier_date   TIMESTAMP,
    order_delivered_customer_date  TIMESTAMP,
    order_estimated_delivery_date  TIMESTAMP
);

CREATE TABLE IF NOT EXISTS olist.order_items (
    order_id             VARCHAR(32),
    order_item_id        INTEGER,
    product_id           VARCHAR(32),
    seller_id            VARCHAR(32),
    shipping_limit_date  TIMESTAMP,
    price                 NUMERIC(12, 2),
    freight_value         NUMERIC(12, 2)
);

-- Raw landing tables intentionally have no primary-key, not-null, or foreign-
-- key constraints. This lets the quality checks find bad rows instead of the
-- import failing before they can be inspected.
CREATE INDEX IF NOT EXISTS idx_customers_customer_id
    ON olist.customers (customer_id);

CREATE INDEX IF NOT EXISTS idx_sellers_seller_id
    ON olist.sellers (seller_id);

CREATE INDEX IF NOT EXISTS idx_products_product_id
    ON olist.products (product_id);

CREATE INDEX IF NOT EXISTS idx_orders_order_id
    ON olist.orders (order_id);

CREATE INDEX IF NOT EXISTS idx_orders_customer_id
    ON olist.orders (customer_id);

CREATE INDEX IF NOT EXISTS idx_orders_purchase_timestamp
    ON olist.orders (order_purchase_timestamp);

CREATE INDEX IF NOT EXISTS idx_order_items_product_id
    ON olist.order_items (product_id);

CREATE INDEX IF NOT EXISTS idx_order_items_seller_id
    ON olist.order_items (seller_id);

CREATE INDEX IF NOT EXISTS idx_order_items_order_item_key
    ON olist.order_items (order_id, order_item_id);
