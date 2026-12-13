# Fulfillment and customer experience

## Which orders count?

The [quality report](results/quality.txt) reconciles 99,441 orders to one row each. Payments include all statuses, including canceled orders. One order lacks a payment record. The sum represents recorded payment value and cannot establish recognized revenue or profit.

Of 96,478 delivered orders, eight lacked usable timing. A delivery is late when its arrival date falls after its estimated date. An arrival later on the promised day counts as on time. We exclude missing dates, arrivals before purchase and promised dates before the purchase day. This leaves **6,534 late and 89,936 on time**. Delivery duration uses elapsed hours divided by 24. The late flag uses calendar days.

## Where to look first

| Destination | Eligible deliveries | Late | Late rate |
| --- | ---: | ---: | ---: |
| São Paulo | 40,494 | 1,820 | 4.49% |
| Rio de Janeiro | 12,350 | 1,495 | 12.11% |
| Minas Gerais | 11,354 | 519 | 4.57% |
| Bahia | 3,256 | 396 | 12.16% |

São Paulo has the largest recovery workload. Rio and Bahia merit a closer look at delivery promises. In March 2018, the network late rate reached 18.96% and Rio reached 34.49%. Reconstruct handoff and transit intervals for the same seller–destination pairs in February, March and April. Check missing carrier scans separately. Monitor both the late rate and promised lead time so that extending promises alone cannot look like faster fulfillment.

For Rio in 2018, bed, table and bath products accounted for 106 late orders out of 646 eligible (16.41%). Sports and leisure had fewer late orders (85) but a higher rate (18.64%). Test whether the difference persists within comparable routes. Orders can involve multiple categories and sellers. Neither the carrier nor the party responsible for an individual delay is established by these counts.

Of 93,358 unique buyers with delivered orders, 2,801 (3.00%) had multiple delivered orders. This uses customer_unique_id across customer records. Buyers who entered near the end had less time to reorder. Compare cohorts with equal follow-up before treating this percentage as a retention benchmark.

See the [SQL queries](../sql/04_analysis.sql) and [full results](results/analysis.txt). Monthly cohorts use purchase dates. Boundary months are sparse, and rolling rates pool numerators and denominators over three observed months.

## How much did ratings differ?

Each order contributes its mean review score. Across all statuses, 99,224 review records correspond to 98,673 reviewed orders. For the delivery comparison, 95,824 eligible orders have reviews.

| Delivery | Reviewed | Mean score | Score ≤ 2 | Low share |
| --- | ---: | ---: | ---: | ---: |
| On time | 89,443 | 4.29 | 8,257 | 9.23% |
| Late | 6,381 | 2.27 | 3,979 | 62.36% |

- Welch's two-sided test compares means without imposing equal variances. The late minus on-time difference was **−2.02 points** (95% CI −2.06 to −1.98, p < 0.001). Treating ordinal scores as evenly spaced is an approximation.
- A two-sample proportion test checks a more operational outcome. The difference in low-rating shares was **53.13 percentage points** (95% CI 51.92 to 54.33, p < 0.001). The large counts support the normal approximation.
- An exploratory logistic regression models the log odds of an order-average score ≤ 2 using the late flag, destination state and purchase month as categorical adjustments. Excluding months with fewer than 30 reviewed eligible deliveries removed two observations and avoided unstable estimates for single-order months. Across 95,822 orders the adjusted odds ratio for lateness was **14.80** (95% Wald interval 13.96 to 15.69). This compares odds at the same state and month. It cannot be interpreted as a multiplier of probability.

The tests and model assume independent orders. The 95,824 observations cover 92,747 buyers, and shared sellers or routes could also correlate outcomes. Intervals may be too narrow. The model assumes a common late effect across states and months. Unmeasured order complexity, differences in review participation and reviews submitted before arrival limit causal interpretation. Realized lateness is known only after fulfillment, so this model cannot serve as a checkout risk prediction.

A practical next test would randomize eligible at-risk orders to receive an additional status update or usual service. Compare low-rating shares alongside review response rates and support contacts to detect changes in who responds. The observational gap alone cannot estimate the benefit of messaging.

[R code](../scripts/export.R) · [Test statistics and coefficients](results/statistics.txt)

## Query performance

[Benchmark SQL](../sql/05_optimization.sql) selects all columns for June 2018 using a half-open timestamp range. Both plans returned 6,167 rows. PostgreSQL 16.16 on Apple silicon ran ANALYZE before the comparison. Each plan had one warm-up and three measured executions in the same session.

| Plan | Measured times (ms) | Median (ms) |
| --- | --- | ---: |
| Sequential scan | 4.497, 4.463, 4.535 | 4.497 |
| Bitmap heap scan via purchase timestamp B-tree | 0.731, 0.711, 0.685 | 0.711 |

The indexed median was about 84% lower for this query. The sequential scan filtered out 93,274 rows. The bitmap scan still touched many heap pages, so this result depends on the warm cache and selectivity. The measurements exclude index construction, client transfer and ongoing maintenance. No speedup is assumed for full-table reporting or the seller lookup index. [Actual plans with buffers](results/plans.txt)
