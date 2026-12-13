# Run after scripts/run.sh, from the project root.
setwd("dashboard")
source("app.R")
testServer(server, {
  session$setInputs(year="All years", state="All states", group="Seller")
  stopifnot(nrow(selected()) == 99441, nrow(eligible()) == 96470,
            sum(eligible()$late_flag) == 6534,
            grepl("93.23%",output$cards$html, fixed=TRUE))
  session$setInputs(year="2018",state="RJ",group="Category")
  stopifnot(nrow(selected()) == 6571, nrow(eligible()) == 6342,
            sum(eligible()$late_flag) == 871,
            grepl("34.49%", output$trend$html, fixed=TRUE),
            grepl("cama mesa banho", output$exposure$html))
  session$setInputs(year="2016",state="AP")
  stopifnot(nrow(eligible()) == 0, grepl("—",output$cards$html))
})
