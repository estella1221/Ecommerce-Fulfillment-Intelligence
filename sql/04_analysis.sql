SET search_path TO fulfillment;
-- Monthly operational KPIs; payment totals include all order statuses.
SELECT purchase_month, count(*) AS orders, sum(payment_value) AS payment_value_brl,
 count(late_flag) AS eligible_deliveries, round(100*(1-avg(late_flag)),2) AS on_time_pct,
 round(avg(delivery_days),2) AS mean_delivery_days, round(avg(review_score),2) AS rating
FROM order_fact GROUP BY purchase_month ORDER BY purchase_month;
-- Seller exposure, not causal attribution. Multi-seller orders appear once per seller.
WITH metrics AS (
  SELECT seller_id,count(late_flag) AS eligible_orders, sum(late_flag) AS late_orders, avg(late_flag) AS late_rate
  FROM seller_order_fact GROUP BY seller_id HAVING count(late_flag)>=30
)
SELECT *,dense_rank() OVER(ORDER BY late_rate DESC) AS risk_rank
FROM metrics ORDER BY risk_rank,seller_id LIMIT 15;
-- Category exposure: one row per order-category pair.
SELECT category,count(late_flag) AS eligible_orders,round(100*avg(late_flag),2) AS late_pct
FROM category_order_fact GROUP BY category HAVING count(late_flag)>=30 ORDER BY late_pct DESC;
-- Weighted rolling three observed months; boundary months may be incomplete.
WITH monthly AS (
  SELECT purchase_month,sum(late_flag) AS late_orders,count(late_flag) AS eligible
  FROM order_fact GROUP BY purchase_month
)
SELECT *,round(100*sum(late_orders) OVER w / nullif(sum(eligible) OVER w,0),2) AS rolling_late_pct
FROM monthly WINDOW w AS (ORDER BY purchase_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) ORDER BY purchase_month;
SELECT late_flag,count(review_score) AS reviewed_orders,round(avg(review_score),2) AS mean_rating
FROM order_fact WHERE late_flag IS NOT NULL GROUP BY late_flag;

WITH customer_counts AS (
  SELECT customer_unique_id,count(*) AS orders
  FROM order_fact WHERE order_status='delivered' GROUP BY customer_unique_id
)
SELECT count(*) AS customers,count(*) FILTER(WHERE orders>1) AS repeat_customers,
       round(100.0*count(*) FILTER(WHERE orders>1)/nullif(count(*),0),2) AS repeat_pct FROM customer_counts;

-- Compare workload (late count) and risk (rate) against the network.
SELECT customer_state, count(late_flag) AS eligible, sum(late_flag) AS late,
       round(100*avg(late_flag),2) AS late_pct,
       round(100*(avg(late_flag)-(SELECT avg(late_flag) FROM order_fact)),2) AS gap_pp
FROM order_fact GROUP BY customer_state ORDER BY late DESC;

SELECT count(*) AS orders, sum(payment_value) AS brl, count(*) FILTER (WHERE payment_value IS NULL) AS unpaid_or_missing,
       count(late_flag) AS eligible, sum(late_flag) AS late, round(100*avg(late_flag),2) AS late_pct
FROM order_fact;

SELECT late_flag, count(*) AS eligible, count(review_score) AS reviewed,
       count(*) FILTER (WHERE review_score <= 2) AS low,
       round(100.0*count(*) FILTER (WHERE review_score <= 2)/nullif(count(review_score),0),2) AS low_pct
FROM order_fact WHERE late_flag IS NOT NULL GROUP BY late_flag;

-- Where was the March peak concentrated?
SELECT customer_state, count(late_flag) AS eligible, sum(late_flag) AS late,
       round(100*avg(late_flag),2) AS late_pct
FROM order_fact WHERE purchase_month = '2018-03-01'
GROUP BY customer_state HAVING count(late_flag)>=30 ORDER BY late DESC LIMIT 5;
