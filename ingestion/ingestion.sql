-- Active: 1790185795336@@127.0.0.1@5432@ecommerce_dbt
\set ON_ERROR_STOP on
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE IF NOT EXISTS bronze.customers (
    customer_id INT,
    full_name VARCHAR(50),
    email VARCHAR(50),
    city VARCHAR(40),
    state VARCHAR(40), 
    city_tier INT,      --zmena
    signup_date DATE,
    is_prime SMALLINT,
    _source_file TEXT DEFAULT 'ecm_customers.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);
CREATE TABLE IF NOT EXISTS bronze.order_items (
    item_id INT,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2), 
    discount_pct INT, -- toto ma byt int
    _source_file TEXT DEFAULT 'ecm_order_items.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.orders (
    order_id INT,
    customer_id INT,
    order_date DATE,
    channel VARCHAR(20),
    payment_method VARCHAR(20),
    coupon_code VARCHAR(30),
    status VARCHAR(30),
    delivered DATE,
    _source_file TEXT DEFAULT 'ecm_orders.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.products (
    product_id INT,
    category VARCHAR(100),
    product_name VARCHAR(100),
    list_price INT,
    seller_city VARCHAR(40),
    launched_on DATE,
    _source_file TEXT DEFAULT 'ecm_products.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.returns (
    return_id INT,
    item_id INT,
    reason VARCHAR(100),
    requested_date DATE,
    refund_amount DECIMAL(10,2),
    _source_file TEXT DEFAULT 'ecm_returns.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

BEGIN;

TRUNCATE bronze.customers,
bronze.order_items,
bronze.orders,
bronze.products,
bronze.returns;

\COPY bronze.customers (customer_id, full_name, email, city, state, city_tier, signup_date, is_prime) FROM 'data/ecm_customers.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',')
\COPY bronze.order_items (item_id, order_id, product_id, quantity, unit_price, discount_pct) FROM 'data/ecm_order_items.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',')
\COPY bronze.orders (order_id, customer_id, order_date, channel, payment_method, coupon_code, status, delivered) FROM 'data/ecm_orders.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',')
\COPY bronze.products (product_id, category, product_name, list_price, seller_city, launched_on) FROM 'data/ecm_products.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',')
\COPY bronze.returns (return_id, item_id, reason, requested_date, refund_amount) FROM 'data/ecm_returns.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',')
COMMIT;