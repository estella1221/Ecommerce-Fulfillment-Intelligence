SET search_path TO fulfillment;
-- Structural checks must return zero; missing delivery/review coverage is diagnostic.
SELECT 'order_grain_difference' AS check_name, (SELECT count(*) FROM orders)-(SELECT count(*) FROM order_fact) AS affected_rows
UNION ALL SELECT 'duplicate_fact_ids',count(*)-count(DISTINCT order_id) FROM order_fact
UNION ALL SELECT 'delivered_without_valid_timing', count(*) FROM order_fact WHERE order_status='delivered' AND late_flag IS NULL
UNION ALL SELECT 'missing_review',count(*) FROM order_fact WHERE review_score IS NULL;
SELECT order_status,count(*) FROM orders GROUP BY order_status ORDER BY count(*) DESC;
SELECT count(*) AS source_reviews, count(DISTINCT order_id) AS reviewed_orders FROM reviews;
TABLE load_log;
DO $$
BEGIN
  IF EXISTS (SELECT order_id FROM orders EXCEPT SELECT order_id FROM order_fact)
     OR (SELECT count(*) FROM orders) <> (SELECT count(*) FROM order_fact)
     OR (SELECT sum(payment_value) FROM payments) IS DISTINCT FROM
        (SELECT sum(payment_value) FROM order_fact)
     OR (SELECT sum(price) FROM order_items) IS DISTINCT FROM
        (SELECT sum(merchandise_value) FROM order_fact)
     OR (SELECT count(*) FROM order_items) IS DISTINCT FROM
        (SELECT sum(item_count) FROM order_fact)
     OR EXISTS (SELECT 1 FROM order_fact WHERE order_status <> 'delivered' AND late_flag IS NOT NULL)
     OR EXISTS (SELECT 1 FROM seller_order_fact GROUP BY seller_id,order_id HAVING count(*)>1)
  THEN RAISE EXCEPTION 'Fact reconciliation failed';
  END IF;
END $$;
