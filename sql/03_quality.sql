SET search_path TO fulfillment;
-- Structural checks must return zero; missing delivery/review coverage is diagnostic.
SELECT 'order_grain_difference' AS check_name, (SELECT count(*) FROM orders)-(SELECT count(*) FROM order_fact) AS affected_rows
UNION ALL SELECT 'duplicate_fact_ids',count(*)-count(DISTINCT order_id) FROM order_fact
UNION ALL SELECT 'delivered_without_valid_timing', count(*) FROM order_fact WHERE order_status='delivered' AND late_flag IS NULL
UNION ALL SELECT 'missing_review',count(*) FROM order_fact WHERE review_score IS NULL;
SELECT order_status,count(*) FROM orders GROUP BY order_status ORDER BY count(*) DESC;
SELECT count(*) AS source_reviews, count(DISTINCT order_id) AS reviewed_orders FROM reviews;
