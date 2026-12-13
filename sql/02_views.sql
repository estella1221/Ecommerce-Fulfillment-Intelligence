SET search_path TO fulfillment;

-- Compare local calendar dates. NULL means an order cannot enter the rate.
CREATE FUNCTION is_late(status text, bought timestamp, arrived timestamp, promise timestamp)
RETURNS integer LANGUAGE sql IMMUTABLE STRICT AS $$
  SELECT CASE WHEN status = 'delivered' AND arrived >= bought AND promise::date >= bought::date
              THEN (arrived::date > promise::date)::int END
$$;

-- Roll up each child separately before joining the three one-to-many relationships.
CREATE MATERIALIZED VIEW order_fact AS
WITH items AS (
  SELECT order_id, sum(price) AS merchandise_value, sum(freight_value) AS freight_value,
         count(*) AS item_count
  FROM order_items GROUP BY order_id
), pay AS (
  SELECT order_id, sum(payment_value) AS payment_value FROM payments GROUP BY order_id
), rev AS (
  SELECT order_id, avg(review_score) AS review_score FROM reviews GROUP BY order_id
)
SELECT o.order_id, o.customer_id, c.customer_unique_id, c.customer_state, o.order_status,
       o.order_purchase_timestamp AS purchased_at,
       date_trunc('month',o.order_purchase_timestamp)::date AS purchase_month,
       is_late(o.order_status, o.order_purchase_timestamp, o.order_delivered_customer_date,
               o.order_estimated_delivery_date) AS late_flag,
       CASE WHEN o.order_status='delivered' AND o.order_delivered_customer_date >= o.order_purchase_timestamp
            THEN extract(epoch FROM o.order_delivered_customer_date-o.order_purchase_timestamp)/86400
       END AS delivery_days,
       i.merchandise_value, i.freight_value, i.item_count, p.payment_value, r.review_score
FROM orders o
JOIN customers c USING(customer_id)
LEFT JOIN items i USING(order_id)
LEFT JOIN pay p USING(order_id)
LEFT JOIN rev r USING(order_id);

CREATE UNIQUE INDEX fact_order_idx ON order_fact(order_id);

CREATE VIEW dim_month AS
SELECT DISTINCT purchase_month, extract(year FROM purchase_month)::int AS purchase_year,
       extract(quarter FROM purchase_month)::int AS purchase_quarter
FROM order_fact;

-- Keep payment amounts out of both exposure views.
CREATE VIEW seller_order_fact AS
SELECT DISTINCT i.seller_id, f.order_id, f.purchase_month, f.late_flag, f.review_score
FROM order_items i JOIN order_fact f USING(order_id);

CREATE VIEW category_order_fact AS
SELECT DISTINCT coalesce(p.product_category_name,'unknown') AS category,
       f.order_id, f.purchase_month, f.late_flag
FROM order_items i JOIN products p USING(product_id) JOIN order_fact f USING(order_id);
