# Use the same libpq connection settings as the loader.
for (view in c("order_fact", "seller_order_fact", "category_order_fact", "dim_month")) {
  cmd <- sprintf("\\copy (SELECT * FROM fulfillment.%s) TO 'outputs/%s.csv' CSV HEADER", view, view)
  stopifnot(system2("psql", c("-X", "-v", "ON_ERROR_STOP=1", "-c", shQuote(cmd))) == 0)
}
d <- read.csv("outputs/order_fact.csv", colClasses="character")
stopifnot(!anyDuplicated(d$order_id))
x <- subset(d, !is.na(late_flag) & late_flag != "" & review_score != "")
x$review_score <- as.numeric(x$review_score)
x$late_flag <- as.integer(x$late_flag)
x$low_rating <- as.integer(x$review_score <= 2)
late <- x$review_score[x$late_flag == 1]
on_time <- x$review_score[x$late_flag == 0]
# Explicit order makes the contrast late minus on-time.
months <- table(x$purchase_month)
model_data <- subset(x, purchase_month %in% names(months[months >= 30]))
fit <- glm(low_rating ~ late_flag + factor(customer_state) + factor(purchase_month),
           data=model_data, family=binomial())
stopifnot(fit$converged, nobs(fit)==nrow(model_data), !anyNA(coef(fit)))
capture.output({
  print(t.test(late, on_time))
  print(prop.test(c(sum(late<=2),sum(on_time<=2)), c(length(late),length(on_time)), correct=FALSE))
  print(nobs(fit))
  print(summary(fit))
  print(exp(c(OR=coef(fit)["late_flag"], confint.default(fit,"late_flag"))))
  print(c(orders=nrow(x), buyers=length(unique(x$customer_unique_id))))
}, file="outputs/statistics.txt")
