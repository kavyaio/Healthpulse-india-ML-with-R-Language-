# Check the link between the website inputs and the saved models.
# Run from the project folder after installing the packages.
source("app.R")
for (task in c("diabetes", "covid")) {
  winner <- if (task == "diabetes") "KNN" else "Forest"
  answers <- read.csv(paste0("results/", task, "_answers.csv"))
  # Try a positive and a negative prediction from the saved test run.
  for (label in unique(answers$predicted)) {
    i <- which(answers$predicted == label)[1]
    profile <- as.list(people[answers$row[i], fields[[task]]])
    stopifnot(classify(task, profile, winner) == label)
    for (method in names(names_model)) {
      answer <- classify(task, profile, method)
      stopifnot(answer %in% answers$actual)
    }
  }
}
bad <- as.list(people[1, fields$diabetes])
bad$Age <- -5
stopifnot(classify("diabetes", bad, "KNN") == "Check the age, BMI and active days.")
stopifnot(classify("covid", list(), "Forest") == "Please fill every field.")
# Verify that the available charts can be built with the supplied data.
for (name in c("bar", "hist", "pie", "box", "heat", "line", "reg")) {
  data <- chart_data(name, "Gujarat", "multiple")
  chart <- plotly_build(draw_chart(name, data))
  stopifnot(length(chart$x$data) > 0, nrow(chart_table(name, data)) > 0)
}
cat("Both classifiers, validation checks and seven charts passed.\n")
