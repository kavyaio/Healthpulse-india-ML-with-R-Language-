# Helpers for the HTML dropdowns and tables.
state_options <- function(data) {
  tagList(lapply(sort(unique(data$state_ut)), function(place) {
    tags$option(value = place, selected = if (place == "Gujarat") "selected", place)
  }))
}

# Use HTML table tags so the same design works for every dataset.
make_table <- function(data) {
  heading <- tags$tr(lapply(names(data), function(title) tags$th(scope = "col", title)))
  rows <- lapply(seq_len(nrow(data)), function(i) {
    tags$tr(lapply(data, function(column) tags$td(as.character(column[i]))))
  })
  tags$div(class = "scroll", tags$table(tags$thead(heading), tags$tbody(rows)))
}
percent <- function(x) sprintf("%.2f%%", x * 100)
names_model <- c(Tree = "Decision Tree", Forest = "Random Forest",
                 KNN = "KNN", KNN_PCA = "KNN + PCA")
diabetes_test <- read.csv("results/diabetes_test.csv")
covid_test <- read.csv("results/covid_test.csv")

# Read saved scores instead of typing numbers into the website.
model_tables <- function(task) {
  req(task %in% c("diabetes", "covid"))
  file <- paste0("results/", task, "_")
  scores <- read.csv(paste0(file, "comparison.csv"))
  answers <- read.csv(paste0(file, "answers.csv"))
  test <- read.csv(paste0(file, "test.csv"))
  pca <- read.csv(paste0(file, "pca.csv"))
  scores$Model <- names_model[scores$Model]
  for (key in c("Accuracy", "Precision", "Recall", "F1")) scores[[key]] <- percent(scores[[key]])
  positive <- if (task == "covid") "Positive" else "Yes"
  actual <- answers$actual == positive
  guessed <- answers$predicted == positive
  matrix <- data.frame(Actual = c("Positive", "Negative"),
    "Predicted positive" = c(sum(actual & guessed), sum(!actual & guessed)),
    "Predicted negative" = c(sum(actual & !guessed), sum(!actual & !guessed)),
    check.names = FALSE)
  metrics <- data.frame(Accuracy = percent(test$Accuracy[1]), Precision = percent(test$Precision[1]),
                        Recall = percent(test$Recall[1]), F1 = percent(test$F1[1]))
  tagList(
    tags$h2("Five-fold validation"), make_table(scores[,1:6]),
    tags$p(paste("PCA kept", pca$Components, "components from", pca$Inputs,
                 "inputs at 95% variance. We prefer the simpler model when scores tie.")),
    tags$h2(paste("Final test ·", names_model[test$Model[1]])), make_table(metrics),
    tags$p(paste("Always guessing the most common label gave", percent(test$Accuracy[2]),
                 "accuracy and missed every positive.")),
    tags$h2("Confusion matrix"), make_table(matrix),
    tags$p(paste("The model missed", sum(actual & !guessed), "of", sum(actual),
                 "positive examples and raised", sum(!actual & guessed), "false alarms.")),
    tags$details(tags$summary("Model inputs and settings"),
      tags$p(paste(fields[[task]], collapse = ", ")),
      tags$p("cp controls tree pruning. mtry is the number of inputs considered at a forest split. k is the number of neighbours."))
  )
}
