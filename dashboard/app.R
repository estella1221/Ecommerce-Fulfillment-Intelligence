library(shiny)
read_fact <- function(view) read.csv(file.path("../outputs", paste0(view, ".csv")))
orders <- read_fact("order_fact")
sellers <- read_fact("seller_order_fact")
categories <- read_fact("category_order_fact")
num <- function(x) formatC(x, format="d", big.mark=",")
pct <- function(x) if (is.finite(x)) sprintf("%.2f%%", 100*x) else "—"
card <- function(label, value, note) div(class="box", tags$small(label), h2(value), span(note))
panel <- function(title, note, id) div(class="box", h4(title), span(note), uiOutput(id))

ui <- fluidPage(
  tags$head(tags$style(HTML(paste(readLines("style.css"),collapse="\n")))),
  div(class="wrap",
    div(class="top",
        div(tags$small("OLIST   /   BRAZIL     •     OPERATIONS"), h1("Fulfillment performance")),
        selectInput("year","Purchase year",c("All years",sort(unique(substr(orders$purchase_month,1,4)))),selectize=FALSE),
        selectInput("state","Destination",c("All states",sort(unique(orders$customer_state))),selectize=FALSE)),
    uiOutput("cards",class="cards"),
    div(class="pair",
        panel("Late deliveries by purchase month","Months with 30+ eligible orders • Hover for counts","trend"),
        panel("Customer ratings","Average score out of 5 • Low means 2 or below","ratings")),
    div(class="pair",
        div(class="box",
            div(class="rowhead",h4("Exposure to delays"),radioButtons("group",NULL,c("Seller","Category"),inline=TRUE)),
            span("Top five by late orders • Minimum 30 eligible per group"),uiOutput("exposure")),
        panel("Destination states","Most late orders in selected year • All states for context","states")),
    tags$footer("Payments include all statuses. Delivery rates use delivered orders with valid dates. Orders can involve multiple sellers or categories. Boundary months may be partial.")
  )
)
server <- function(input,output,session) {
  period <- reactive({
    if (input$year=="All years") orders else orders[substr(orders$purchase_month,1,4)==input$year,]
  })
  selected <- reactive({
    d <- period()
    if (input$state=="All states") d else d[d$customer_state==input$state,]
  })
  eligible <- reactive({
    d <- selected()
    d[!is.na(d$late_flag),]
  })
  output$cards <- renderUI({
    d <- selected()
    e <- eligible()
    tagList(card("Orders",num(nrow(d)),"All statuses"),
            card("Payments",paste("R$",formatC(sum(d$payment_value,na.rm=TRUE),format="f",digits=0,big.mark=",")),"Recorded value in BRL"),
            card("On time",pct(1-mean(e$late_flag)),paste(num(nrow(e)),"eligible deliveries")),
            card("Late orders",num(sum(e$late_flag)),paste(pct(mean(e$late_flag)),"of eligible")))
  })
  output$trend <- renderUI({
    by_month <- split(eligible()$late_flag, eligible()$purchase_month)
    groups <- by_month[lengths(by_month)>=30]
    validate(need(length(groups)>0,"Too few deliveries to compare months."))
    rates <- sapply(groups,mean)
    peak <- which.max(rates)
    div(class="trend",lapply(seq_along(groups),function(i){
      date <- format(as.Date(names(groups)[i]),"%b %y")
      div(class="month",title=paste(date,pct(rates[i]),num(sum(groups[[i]])),"late of",num(length(groups[[i]]))),
          if (i==peak) strong(pct(rates[i])),
          div(class=if(i==peak)"peak" else "column",style=sprintf("height:%.1fpx",115*rates[i]/max(.01,rates))),
          span(if(length(groups)<=8 || (i-1)%%4==0) date else ""))
    }))
  })
  output$ratings <- renderUI({
    d <- eligible()
    lapply(0:1,function(i){
      x <- na.omit(d$review_score[d$late_flag==i])
      div(class="score", div(class="rowhead",tags$b(c("On time","Late")[i+1]),
          strong(if(length(x)) sprintf("%.2f",mean(x)) else "—")),
          div(class="track",div(class=if(i)"peak" else "column",
              style=sprintf("width:%.2f%%",if(length(x)) 20*mean(x) else 0))),
          span(paste(num(length(x)),"reviewed  • ",pct(mean(x<=2)),"low ratings")))
    })
  })
  ranking <- function(d,key) {
    g <- split(d$late_flag,d[[key]])
    g <- g[lengths(g)>=30]
    validate(need(length(g)>0,"No group has 30 eligible orders."))
    late <- sapply(g,sum)
    idx <- head(order(-late,names(g)),5)
    tags$table(tags$thead(tags$tr(lapply(c(key,"Eligible","Late","Late %"),tags$th))),
      tags$tbody(lapply(idx,function(i){
        label <- names(g)[i]
        tags$tr(tags$td(title=label,if(key=="seller_id") substr(label,1,10) else gsub("_"," ",label)),
          tags$td(num(length(g[[i]]))),tags$td(num(late[i])),tags$td(pct(mean(g[[i]]))))
      })))
  }
  output$states <- renderUI({
    d <- period()
    ranking(d[!is.na(d$late_flag),],"customer_state")
  })
  output$exposure <- renderUI({
    seller <- input$group=="Seller"
    d <- if(seller) sellers else categories
    ranking(d[d$order_id %in% eligible()$order_id,],if(seller)"seller_id" else "category")
  })
}
shinyApp(ui,server)
