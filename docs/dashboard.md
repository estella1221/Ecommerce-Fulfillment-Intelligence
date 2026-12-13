# Dashboard guide

Tableau was unavailable on the development machine. The [Shiny app](../dashboard/app.R) runs locally from the exported CSVs without a live database connection. Restart the app after refreshing the extracts.

1. Start with all years and destinations. Hover over March 2018 to see the late count and denominator. Orange identifies the highest visible monthly rate.
2. Select 2018 and RJ, then switch from Seller to Category. The state table keeps all destinations in the selected year for comparison.
3. Check the rating denominators. An order must have valid delivery timing and a review to appear in this panel.

![Rio de Janeiro in 2018 with category exposure and the March peak](rio.png)

Monthly bars and rankings omit groups with fewer than 30 eligible orders. Bars represent observed months, so gaps in coverage compress the timeline. Rankings use late counts to surface operational workload. The SQL risk ranking uses rates. Seller labels show the first ten characters, with full IDs on hover. Payments are rounded to whole reais in the dashboard.

## Tableau setup

Use the four local CSVs as logical tables. Relate dim_month to order_fact by purchase_month and each exposure table to order_fact by order_id. Keep the order measures on order_fact. Physical joins across the exposure tables can multiply records.

| Sheet | Calculation |
| --- | --- |
| Orders and payments | COUNTD(order_id) and SUM(payment_value) |
| Delivery trend | AVG(late_flag) by purchase_month, filtered to COUNT(late_flag) ≥ 30 |
| State | SUM(late_flag) and AVG(late_flag) by customer_state |
| Reviews | AVG(review_score) and COUNT(review_score) by non-null late_flag |
| Seller or category | SUM(late_flag) and AVG(late_flag) within the corresponding exposure table |

Validate all-market KPIs against the [SQL results](results/analysis.txt) before sharing screenshots. Keep the order-level extracts private.
