SET search_path TO fulfillment;
CREATE OR REPLACE VIEW order_fact AS
WITH items AS (SELECT order_id, SUM(price) AS merchandise_value, SUM(freight_value) AS freight_value, COUNT(*) AS item_count FROM order_items GROUP BY order_id),
pay AS (SELECT order_id, SUM(payment_value) AS payment_value FROM payments GROUP BY order_id),
rev AS (SELECT order_id, AVG(review_score) AS review_score FROM reviews GROUP BY order_id)
SELECT o.order_id, c.customer_unique_id, c.customer_state, o.order_status, o.order_purchase_timestamp AS purchased_at,
 date_trunc('month',o.order_purchase_timestamp)::date AS purchase_month,
 CASE WHEN o.order_status='delivered' AND o.order_delivered_customer_date >= o.order_purchase_timestamp AND o.order_estimated_delivery_date IS NOT NULL THEN (o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date)::int END AS late_flag,
 CASE WHEN o.order_status='delivered' AND o.order_delivered_customer_date >= o.order_purchase_timestamp THEN extract(epoch FROM o.order_delivered_customer_date-o.order_purchase_timestamp)/86400 END AS delivery_days,
 i.merchandise_value,i.freight_value,i.item_count,p.payment_value,r.review_score
FROM orders o JOIN customers c USING(customer_id) LEFT JOIN items i USING(order_id) LEFT JOIN pay p USING(order_id) LEFT JOIN rev r USING(order_id);
CREATE OR REPLACE VIEW seller_order_fact AS SELECT DISTINCT i.seller_id, f.order_id, f.purchase_month, f.late_flag, f.review_score FROM order_items i JOIN order_fact f USING(order_id);
