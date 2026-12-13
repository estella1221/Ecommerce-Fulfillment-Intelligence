# E-commerce Fulfillment Intelligence

Where should an operations team investigate missed delivery promises first? This SQL-first analysis follows 99,441 orders from the [Olist Brazilian marketplace](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) from September 2016 through October 2018. It connects delivery performance to customer reviews and distinguishes high-volume destinations from those with unusually high delay rates.

**93.23% on time** · **6,534 late deliveries** · **R$16,008,872.12 in recorded payments**

![Shiny dashboard showing monthly delays, customer ratings, seller exposure and destination states](docs/dashboard.png)

## What I would investigate

- **Start with Rio de Janeiro in March 2018.** Across all months, São Paulo accounted for the most delays (1,820). In March, Rio had more late orders than São Paulo (298 vs. 280) with less than a third as many eligible deliveries. Compare purchase-to-carrier and carrier-to-customer times on those routes before changing promises.
- **Test proactive updates for delayed orders.** Among reviewed deliveries, 62.36% of late orders received an average score of 2 or less, compared with 9.23% of on-time orders. A randomized notification pilot could measure whether earlier communication improves satisfaction.
- **Review sellers in context.** The seller with the largest late count had 172 delays across 1,772 eligible orders. Compare similar routes, months and product mixes before attributing delays to a seller.

[Results and statistical assumptions](docs/analysis.md) · [SQL output](docs/results/analysis.txt) · [Dashboard walkthrough](docs/dashboard.md) · [Data model](docs/model.md)

## Architecture

```mermaid
flowchart LR
  A[Olist CSVs] --> B[R loader and PostgreSQL COPY]
  B --> C[Constrained tables]
  C --> D[Order fact and exposure views]
  D --> E[SQL checks and KPIs]
  D --> F[Local CSV exports]
  F --> G[R tests and logistic regression]
  F --> H[Shiny dashboard]
```

PostgreSQL handles the joins, quality checks, conditional aggregation, rolling rates, rankings and query plans. R orchestrates the load, estimates confidence intervals and serves the dashboard. A June order lookup took 4.497 ms before indexing and 0.711 ms after indexing in a [local benchmark](docs/analysis.md#query-performance).

## Run locally

Use a **dedicated database**. Each load replaces the `fulfillment` schema with `DROP SCHEMA ... CASCADE`, including dependent objects. A failed load rolls back. The script never needs database credentials in source files.

Tested with PostgreSQL 16.16, R 4.5.2 and Shiny 1.14.0. Use PostgreSQL 16 with matching command-line tools on PATH, a running server, Bash, curl, unzip and shasum. On macOS with Homebrew, install `postgresql@16`, add `$(brew --prefix postgresql@16)/bin` to PATH and start the server with `brew services start postgresql@16`. Configure standard PG environment variables or a local .pgpass file if required.

From the repository root, create the database once and install Shiny if needed.

```sh
createdb olist
Rscript -e 'if (!requireNamespace("shiny", quietly=TRUE)) install.packages("shiny", repos="https://cloud.r-project.org")'
```

Then run the pipeline and launch the dashboard.

```sh
export PGDATABASE=olist
bash scripts/run.sh
Rscript -e 'shiny::runApp("dashboard", launch.browser=TRUE)'
```

The first run downloads the [source data](data/README.md). Later runs reuse local CSVs. SQL and dashboard tests run automatically. The optional `bash tests/rollback.sh` checks that a conflicting key leaves the previous fact table intact. Run it after a successful load in the dedicated database.

Local `outputs/` contains four Tableau-compatible CSVs, SQL results, execution plans and R estimates. [Saved evidence](docs/results/) contains aggregate reports only. This independent portfolio project uses public Olist records and has no affiliation with Amazon.
