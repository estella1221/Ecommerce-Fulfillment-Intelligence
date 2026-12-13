library(DBI)
library(RPostgres)
main <- function() {
 con <- dbConnect(Postgres(),dbname=Sys.getenv('PGDATABASE','olist'),host=Sys.getenv('PGHOST','localhost'),port=as.integer(Sys.getenv('PGPORT','5432')))
 on.exit(dbDisconnect(con))
 dir.create('outputs',showWarnings=FALSE)
 d <- dbGetQuery(con,'SELECT * FROM fulfillment.order_fact')
 stopifnot(!anyDuplicated(d$order_id))
 write.csv(d,'outputs/order_fact.csv',row.names=FALSE)
 write.csv(dbGetQuery(con,'SELECT * FROM fulfillment.seller_order_fact'),'outputs/seller_order_fact.csv',row.names=FALSE)
 x <- subset(d,!is.na(late_flag) & !is.na(review_score))
 if(length(unique(x$late_flag))==2 && all(table(x$late_flag)>1)) {
  capture.output(t.test(review_score~late_flag,data=x), file='outputs/rating_test.txt')
  x$low_rating <- as.integer(x$review_score<=2)
  if(length(unique(x$low_rating))==2) capture.output(summary(glm(low_rating~late_flag+factor(customer_state),data=x,family=binomial())),file='outputs/rating_model.txt')
 }
}
main()
