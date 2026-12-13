SET search_path TO fulfillment;
-- Repeatable benchmark on the freshly loaded schema. Warm both paths once.
DROP INDEX IF EXISTS orders_purchase_idx;
ANALYZE orders;
PREPARE june AS SELECT * FROM orders
WHERE order_purchase_timestamp >= '2018-06-01' AND order_purchase_timestamp < '2018-07-01';
EXPLAIN (ANALYZE, BUFFERS) EXECUTE june;
EXPLAIN (ANALYZE, BUFFERS) EXECUTE june;
EXPLAIN (ANALYZE, BUFFERS) EXECUTE june;
EXPLAIN (ANALYZE, BUFFERS) EXECUTE june;
CREATE INDEX orders_purchase_idx ON orders(order_purchase_timestamp);
EXPLAIN (ANALYZE, BUFFERS) EXECUTE june;
EXPLAIN (ANALYZE, BUFFERS) EXECUTE june;
EXPLAIN (ANALYZE, BUFFERS) EXECUTE june;
EXPLAIN (ANALYZE, BUFFERS) EXECUTE june;
DEALLOCATE june;
CREATE INDEX IF NOT EXISTS items_seller_idx ON order_items(seller_id);
