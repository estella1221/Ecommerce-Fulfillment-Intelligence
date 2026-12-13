# E-commerce Fulfillment Intelligence

A SQL-first business intelligence project investigating delivery reliability, seller exposure and customer experience using the public Olist marketplace dataset. Independent portfolio project, not Amazon data.

## Business objective
Identify where late deliveries concentrate, monitor fulfillment performance, and assess whether delivery delays are associated with poor reviews.

## Architecture
Raw CSV → transactional R load → PostgreSQL relational tables → order-grain analytical views → SQL KPIs → Tableau-ready exports and R statistical analysis.

## Reproduce locally
1. Install PostgreSQL and R. Create a dedicated database named `olist` (`createdb olist`). Configure PostgreSQL credentials using standard PG environment variables or `.pgpass`; never commit credentials.
2. Download [Olist Brazilian E-Commerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and extract the CSVs into `data/raw/`. Seven source tables are used; geolocation and category translation are not required.
3. From the repository root, run:

```sh
psql -d olist -v ON_ERROR_STOP=1 -f sql/01_schema.sql
Rscript -e 'install.packages(c("DBI","RPostgres","readr"), repos="https://cloud.r-project.org")'
Rscript scripts/etl.R
psql -d olist -v ON_ERROR_STOP=1 -f sql/02_views.sql
psql -d olist -v ON_ERROR_STOP=1 -f sql/03_quality.sql
psql -d olist -v ON_ERROR_STOP=1 -f sql/04_analysis.sql
psql -d olist -v ON_ERROR_STOP=1 -f sql/05_optimization.sql
Rscript scripts/export.R
```

The ETL replaces project tables transactionally on each run. Use a dedicated database. Review quality checks before interpreting results.

## Design decisions
- One row per order in `order_fact`; items, payments and reviews are aggregated before joining to avoid fan-out.
- On-time delivery uses calendar dates and only delivered orders with valid timestamps and an estimated delivery date.
- Payment value is not profit or recognized revenue. Missing payment and review values remain null.
- Seller and category metrics measure exposure, not responsibility for delays. Minimum 30 eligible deliveries for rankings.
- R compares reviewed orders using Welch's test and an exploratory logistic model of low ratings (order-average rating ≤2). Repeated customers, review selection, confounding and ordinal ratings limit inference.

## Status
Source code is provided; full dataset execution, measured query performance, empirical findings and a published Tableau dashboard are not yet verified. No numerical business findings are claimed.

See [dashboard specification](docs/dashboard.md) for the dashboard build specification.
