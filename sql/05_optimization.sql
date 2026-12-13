SET search_path TO fulfillment;
-- Compare actual plans; no speedup assumed. Run on a dedicated project database.
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE order_purchase_timestamp >= '2018-06-01' AND order_purchase_timestamp < '2018-07-01';
CREATE INDEX IF NOT EXISTS orders_purchase_idx ON orders(order_purchase_timestamp);
CREATE INDEX IF NOT EXISTS items_seller_idx ON order_items(seller_id);
CREATE INDEX IF NOT EXISTS reviews_order_idx ON reviews(order_id);
ANALYZE orders;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE order_purchase_timestamp >= '2018-06-01' AND order_purchase_timestamp < '2018-07-01';
