DROP VIEW IF EXISTS v_sales;
DROP TABLE IF EXISTS order_items, orders, products, customers;

CREATE TABLE customers (
    customer_id      VARCHAR(10) PRIMARY KEY,
    name             VARCHAR(100) NOT NULL,
    email            VARCHAR(150),
    gender           VARCHAR(10) NOT NULL,
    city             VARCHAR(50) NOT NULL,
    state            VARCHAR(50) NOT NULL,
    signup_date      DATE NOT NULL,
    customer_segment VARCHAR(20) NOT NULL
);

CREATE TABLE products (
    product_id   VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category     VARCHAR(50) NOT NULL,
    unit_price   NUMERIC(10,2) NOT NULL,
    cost_price   NUMERIC(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id      VARCHAR(10) PRIMARY KEY,
    customer_id   VARCHAR(10) NOT NULL REFERENCES customers,
    order_date    DATE NOT NULL,
    delivery_date DATE,
    order_status  VARCHAR(20) NOT NULL,
    payment_mode  VARCHAR(20) NOT NULL,
    discount_pct  INTEGER NOT NULL CHECK (discount_pct BETWEEN 0 AND 100)
);

CREATE TABLE order_items (
    order_item_id VARCHAR(10) PRIMARY KEY,
    order_id      VARCHAR(10) NOT NULL REFERENCES orders,
    product_id    VARCHAR(10) NOT NULL REFERENCES products,
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    unit_price    NUMERIC(10,2) NOT NULL
);
