# Tableau dashboard specification
Connect to `outputs/order_fact.csv` as a text data source. Use separate seller-order data for seller metrics; do not physically join it to order_fact and sum payments.

- KPI cards: COUNTD(order_id), SUM(payment_value), 1-AVG(late_flag) formatted as percentage, AVG(review_score).
- Monthly trend: purchase_month on columns, AVG(late_flag) on rows, percent format; show eligible order count in tooltip.
- State ranking: customer_state, AVG(late_flag), filter to COUNT(late_flag) >= 30.
- Review comparison: late_flag versus AVG(review_score), include reviewed count.
- Seller ranking on separate sheet: seller_id, AVG(late_flag), minimum 30 non-null late flags.
- Add purchase-month filter to applicable sheets. Label BRL amounts, exclude null late flags from delivery rates, and note partial boundary months.

Publish only after comparing totals to SQL outputs. Do not publish order-level identifiers unnecessarily; use aggregated extracts for public dashboards.
