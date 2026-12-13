library(DBI)
library(RPostgres)
library(readr)
main <- function() {
  con <- dbConnect(Postgres(), dbname=Sys.getenv('PGDATABASE','olist'), host=Sys.getenv('PGHOST','localhost'), port=as.integer(Sys.getenv('PGPORT','5432')))
  on.exit(dbDisconnect(con))
  dbExecute(con, 'SET search_path TO fulfillment')
  files <- c(customers='customers', sellers='sellers', products='products', orders='orders', order_items='order_items', payments='order_payments', reviews='order_reviews')
  dbWithTransaction(con, {
    dbExecute(con,'TRUNCATE fulfillment.reviews, fulfillment.payments, fulfillment.order_items, fulfillment.orders, fulfillment.products, fulfillment.sellers, fulfillment.customers')
    for (tab in names(files)) {
      path <- file.path('data','raw',paste0('olist_',files[[tab]],'_dataset.csv'))
      d <- read_csv(path, col_types=cols(.default=col_character()), show_col_types=FALSE)
      if (nrow(problems(d))) stop(paste('CSV parse errors:',tab))
      expected <- dbListFields(con, Id(schema='fulfillment',table=tab))
      stopifnot(setequal(names(d),expected),nrow(d)>0)
      d <- as.data.frame(d[expected])
      dbAppendTable(con, Id(schema='fulfillment',table=tab), d)
      message(tab, ': ', nrow(d), ' rows')
    }
  })
}
main()
