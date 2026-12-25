# HealthPulse India - open HealthPulse.Rproj, then click Run App in this file.
library(shiny)
library(ggplot2)
library(plotly)
library(caret)

# 1. Read the data once, before anybody opens the website.
people <- read.csv("data/HealthPulse_Synthetic.csv")
rates <- read.csv("data/India_COVID_Positivity.csv")
screening <- read.csv("data/India_Diabetes_Screening.csv")
forecasts <- read.csv("results/historical_predictions.csv")
errors <- read.csv("results/trend_metrics.csv")
source("web_charts.R", local = TRUE)
source("web_tables.R", local = TRUE)

# 2. Load the saved models. We do not need to train them again.
load_model <- function(file) {
  if (!file.exists(file)) return(NULL)
  tryCatch(readRDS(file), error = function(e) NULL)
}
models <- list()
for (task in c("diabetes", "covid")) {
  models[[task]] <- list()
  for (method in names(names_model)) {
    file <- paste0("models/", task, "_", method, ".rds")
    models[[task]][[method]] <- load_model(file)
  }
}

# Each model expects different inputs in the same order used during training.
fields <- list(
  diabetes = c("Age", "BMI", "FamilyHistoryDiabetes", "ActiveDaysPerWeek",
               "FrequentUrination", "ExcessiveThirst"),
  covid = c("Fever", "Cough", "SoreThroat", "Headache", "Fatigue")
)

# Check values in R as well as in the browser.
classify <- function(task, values, method) {
  if (!task %in% names(fields)) return("Select a valid exercise.")
  if (!method %in% names(names_model)) return("Select a valid model.")
  model <- models[[task]][[method]]
  if (is.null(model)) return("Model unavailable. Check the models folder.")
  if (!setequal(names(values), fields[[task]])) return("Please fill every field.")

  # Make a one-row data frame. Never include the answer as an input.
  profile <- as.data.frame(values[fields[[task]]])
  if (nrow(profile) != 1 || !all(sapply(profile, is.numeric)) || anyNA(profile))
    return("Please enter valid numbers.")
  if (task == "diabetes") {
    if (!profile$Age %in% 18:80 || !profile$ActiveDaysPerWeek %in% 0:7 ||
        profile$BMI < 16 || profile$BMI > 41.5 || round(profile$BMI, 1) != profile$BMI)
      return("Check the age, BMI and active days.")
  }
  flags <- setdiff(names(profile), c("Age", "BMI", "ActiveDaysPerWeek"))
  if (!all(unlist(profile[flags]) %in% c(0, 1))) return("Choose Yes or No.")

  # caret applies the saved preprocessing automatically.
  answer <- predict(model, newdata = profile)
  as.character(answer[1])
}

# 3. The HTML template places the R outputs inside the website.
ui <- htmlTemplate("index.html",
  rateOptions = state_options(rates), screeningOptions = state_options(screening),
  diabetesAccuracy = percent(diabetes_test$Accuracy[1]),
  covidAccuracy = percent(covid_test$Accuracy[1]),
  errorTable = make_table(data.frame(Method = c("Previous month", "Simple regression",
    "Multiple regression"), round(errors[, 2:5], 3))))

# 4. Each visitor gets a separate session.
server <- function(input, output, session) {
  # JavaScript sends a fictional profile only when Run model is clicked.
  observeEvent(input$profile, {
    request <- input$profile
    label <- tryCatch(classify(request$task, request$values, request$method),
                      error = function(e) "Prediction unavailable. Check the inputs and packages.")
    session$sendCustomMessage("answer", list(id = request$id, label = label))
  })

  # The overview chart updates when the selected state changes.
  output$overviewChart <- renderPlotly({
    req(input$region)
    trend_plot(subset(rates, state_ut == input$region))
  })
  output$trend_note <- renderText({
    req(input$region)
    rows <- subset(rates, state_ut == input$region)
    peak <- which.max(rows$positivity_pct)
    month <- format(as.Date(paste0(rows$month[peak], "-01")), "%B %Y")
    paste("Peak in this period", paste0(rows$positivity_pct[peak], "%"), "in", month)
  })

  # The chart and its table share the same selection.
  selected <- reactive({
    req(input$graph, input$place, input$method)
    chart_data(input$graph, input$place, input$method)
  })
  output$plot <- renderPlotly({ draw_chart(input$graph, selected()) })
  output$numbers <- renderUI({ make_table(chart_table(input$graph, selected())) })
  output$comparison <- renderUI({ model_tables(input$task) })

  # Source preview and download always use the same filtered rows.
  preview <- reactive({
    req(input$dataset)
    if (input$dataset == "profiles") return(people)
    if (input$dataset == "covid") return(subset(rates, state_ut == input$covidState))
    rows <- subset(screening, state_ut == input$diabetesState)
    if (!isTRUE(input$partial)) rows <- subset(rows, !partial_year)
    rows
  })
  output$sample <- renderUI({ make_table(head(preview(), 10)) })
  output$download <- downloadHandler(
    filename = function() paste0("HealthPulse_", input$dataset, ".csv"),
    content = function(file) write.csv(preview(), file, row.names = FALSE)
  )
}
shinyApp(ui, server)
