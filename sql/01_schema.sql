CREATE SCHEMA IF NOT EXISTS fulfillment;
SET search_path TO fulfillment;

CREATE TABLE customers (
    customer_id text PRIMARY KEY,
    customer_unique_id text NOT NULL CHECK (customer_unique_id <> ''),
    customer_zip_code_prefix text,
    customer_city text,
    customer_state char(2) NOT NULL
);

CREATE TABLE sellers (
    seller_id text PRIMARY KEY,
    seller_zip_code_prefix text,
    seller_city text,
    seller_state char(2) NOT NULL
);

CREATE TABLE products (
    product_id text PRIMARY KEY,
    product_category_name text,
    product_name_lenght integer,
    product_description_lenght integer,
    product_photos_qty integer,
    product_weight_g numeric,
    product_length_cm numeric,
    product_height_cm numeric,
    product_width_cm numeric
);

CREATE TABLE orders (
    order_id text PRIMARY KEY,
    customer_id text NOT NULL REFERENCES customers,
    order_status text NOT NULL CHECK (order_status IN ('delivered','shipped','canceled','unavailable','invoiced','processing','created','approved')),
    order_purchase_timestamp timestamp NOT NULL,
    order_approved_at timestamp,
    order_delivered_carrier_date timestamp,
    order_delivered_customer_date timestamp,
    order_estimated_delivery_date timestamp
);

CREATE TABLE order_items (
    order_id text NOT NULL REFERENCES orders,
    order_item_id integer CHECK (order_item_id > 0),
    product_id text NOT NULL REFERENCES products,
    seller_id text NOT NULL REFERENCES sellers,
    shipping_limit_date timestamp,
    price numeric(12,2) NOT NULL CHECK(price >= 0),
    freight_value numeric(12,2) NOT NULL CHECK(freight_value >= 0),
    PRIMARY KEY(order_id, order_item_id)
);

CREATE TABLE payments (
    order_id text NOT NULL REFERENCES orders,
    payment_sequential integer CHECK (payment_sequential > 0),
    payment_type text,
    payment_installments integer CHECK (payment_installments >= 0),
    payment_value numeric(12,2) NOT NULL CHECK(payment_value >= 0),
    PRIMARY KEY(order_id,payment_sequential)
);

CREATE TABLE reviews (
    review_id text,
    order_id text NOT NULL REFERENCES orders,
    review_score smallint NOT NULL CHECK(review_score BETWEEN 1 AND 5),
    review_comment_title text,
    review_comment_message text,
    review_creation_date timestamp,
    review_answer_timestamp timestamp,
    PRIMARY KEY(order_id, review_id)
);
