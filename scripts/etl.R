# Generate one psql transaction. COPY checks header order and parses multiline reviews.
files <- c(customers="customers", sellers="sellers", products="products",
           orders="orders", order_items="order_items", payments="order_payments",
           reviews="order_reviews")
sql <- c("BEGIN;", "DROP SCHEMA IF EXISTS fulfillment CASCADE;", "\\i sql/01_schema.sql",
         "CREATE TABLE load_log (source text PRIMARY KEY, raw_rows int, kept_rows int);")
for (tab in names(files)) {
  path <- sprintf("data/raw/olist_%s_dataset.csv", files[[tab]])
  fields <- names(read.csv(path, nrows=0, check.names=FALSE))
  stopifnot(all(grepl("^[a-z_]+$", fields)))
  # Drop exact repeats. Conflicting keys fail the transaction.
  sql <- c(sql, sprintf("CREATE TEMP TABLE stage AS TABLE %s WITH NO DATA;", tab),
           sprintf("\\copy stage FROM '%s' WITH (FORMAT csv, HEADER MATCH, FORCE_NULL (%s))",
                   path, paste(fields, collapse=",")),
           sprintf("INSERT INTO %s SELECT DISTINCT * FROM stage;", tab),
           sprintf("INSERT INTO load_log SELECT '%s', count(*), (SELECT count(*) FROM %s) FROM stage;", tab, tab),
           "DROP TABLE stage;")
}
sql <- c(sql, "\\i sql/02_views.sql", "\\i sql/03_quality.sql", "\\i tests/integrity.sql", "COMMIT;")
writeLines(sql, "outputs/load.sql")
stopifnot(system2("psql", c("-X", "-v", "ON_ERROR_STOP=1", "-f", "outputs/load.sql")) == 0)
