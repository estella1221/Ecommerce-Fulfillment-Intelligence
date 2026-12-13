SET search_path TO fulfillment;
-- Date boundary cases only. No test observations enter the analysis.
DO $$
BEGIN
  IF is_late('delivered','2018-01-01','2018-01-02 23:59','2018-01-02') IS DISTINCT FROM 0
     OR is_late('delivered','2018-01-01','2018-01-03','2018-01-02') IS DISTINCT FROM 1
     OR is_late('delivered','2018-01-01',NULL,'2018-01-02') IS NOT NULL
     OR is_late('canceled','2018-01-01','2018-01-03','2018-01-02') IS NOT NULL
     OR is_late('delivered','2018-01-02','2018-01-01','2018-01-03') IS NOT NULL
  THEN RAISE EXCEPTION 'Delivery date boundary failed';
  END IF;

  -- Reference totals for the pinned release, including split payments and multiple reviews.
  IF (SELECT count(*) FROM order_fact) <> 99441
     OR (SELECT count(late_flag) FROM order_fact) <> 96470
     OR (SELECT sum(late_flag) FROM order_fact) IS DISTINCT FROM 6534
     OR (SELECT sum(payment_value) FROM order_fact) IS DISTINCT FROM 16008872.12
     OR (SELECT count(*) FROM category_order_fact) <> 99470
     OR (SELECT count(*) FROM seller_order_fact) <> 100010
     OR EXISTS (
        SELECT 1 FROM order_fact f
        LEFT JOIN (SELECT order_id, sum(payment_value) total FROM payments GROUP BY order_id) p USING(order_id)
        LEFT JOIN (SELECT order_id, avg(review_score) score FROM reviews GROUP BY order_id) r USING(order_id)
        WHERE f.payment_value IS DISTINCT FROM p.total OR f.review_score IS DISTINCT FROM r.score
     )
  THEN RAISE EXCEPTION 'Unexpected Olist snapshot or duplicated measures';
  END IF;
END $$;
