# Run this script in a fresh R session to check the saved models.
library(caret)
people <- read.csv("data/HealthPulse_Synthetic.csv")

for (task in c("diabetes", "covid")) {
  prefix <- paste0("results/", task, "_")
  training <- read.csv(paste0(prefix, "training_rows.csv"))$row
  answers <- read.csv(paste0(prefix, "answers.csv"))
  comparison <- read.csv(paste0(prefix, "comparison.csv"))
  winner <- readRDS(paste0("models/", task, ".rds"))

  # Every row must be in just one of the two groups.
  stopifnot(identical(sort(c(training, answers$row)), seq_len(nrow(people))))
  stopifnot(length(winner$control$index) == 5)
  target <- if (task == "diabetes") "SimulatedDiabetes" else "SimulatedCOVIDTest"
  stopifnot(all(answers$actual == people[answers$row, target]))

  # Check that all four fits used the same folds and excluded both answers.
  for (name in comparison$Model) {
    fit <- readRDS(paste0("models/", task, "_", name, ".rds"))
    stopifnot(identical(fit$control$index, winner$control$index))
    stopifnot(!any(fit$coefnames %in% c("DataSource","SimulatedDiabetes","SimulatedCOVIDTest")))
    stopifnot(nrow(fit$trainingData) == length(training))
    stopifnot(nrow(fit$results) == 3)
    stopifnot(abs(mean(fit$resample$F1) - comparison$F1[comparison$Model == name]) < 1e-8)
  }

  # Use only the inputs the winner expects. Reproduce the original test answers.
  inputs <- people[answers$row, winner$coefnames]
  prediction <- predict(winner, newdata = inputs)
  stopifnot(all(prediction == answers$predicted))
  cat(task, "- all checks passed\n")
  print(table(Actual = answers$actual, Predicted = prediction))
}
