# caret calls this function after each practice round.
# obs means actual answer. pred means model answer.
scores <- function(data, lev, model = NULL) {
  actual <- data$obs
  predicted <- data$pred
  positive <- lev[1]

  # Count correct positive answers and the two types of mistakes.
  tp <- sum(actual == positive & predicted == positive)
  fp <- sum(actual != positive & predicted == positive)
  fn <- sum(actual == positive & predicted != positive)

  accuracy <- mean(actual == predicted)
  precision <- tp / (tp + fp)
  recall <- tp / (tp + fn)
  f1 <- 2 * tp / (2 * tp + fp + fn)
  c(Accuracy = accuracy, Precision = precision, Recall = recall, F1 = f1)
}

report_results <- function(models, task, rows, training, testing) {
  dir.create("models", showWarnings = FALSE)
  dir.create("results", showWarnings = FALSE)
  prefix <- paste0("results/", task, "_")
  write.csv(data.frame(row = rows), paste0(prefix, "training_rows.csv"), row.names = FALSE)
  comparison <- data.frame()
  folds <- data.frame()

  # Each model tried three settings. Keep the best setting for each one.
  for (name in names(models)) {
    fit <- models[[name]]
    setting <- names(fit$bestTune)[1]
    value <- fit$bestTune[[setting]]
    best <- fit$results[fit$results[[setting]] == value, ]
    row <- data.frame(Model = name, Setting = paste(setting, value),
                      best[, c("Accuracy", "Precision", "Recall", "F1", "F1SD")])
    comparison <- rbind(comparison, row)
    folds <- rbind(folds, data.frame(Model = name, fit$resample))
    saveRDS(fit, paste0("models/", task, "_", name, ".rds"))
  }

  # Higher F1 wins. Break ties by recall, then prefer the simpler model.
  simplicity <- match(comparison$Model, c("Tree", "KNN", "KNN_PCA", "Forest"))
  ranking <- order(-comparison$F1, -comparison$Recall, simplicity)
  comparison <- comparison[ranking, ]
  print(comparison)
  write.csv(comparison, paste0(prefix, "comparison.csv"), row.names = FALSE)
  write.csv(folds, paste0(prefix, "folds.csv"), row.names = FALSE)

  # Count how many new columns PCA kept.
  rotation <- models$KNN_PCA$preProcess$rotation
  pca <- data.frame(Inputs = nrow(rotation), Components = ncol(rotation))
  print(pca)
  write.csv(pca, paste0(prefix, "pca.csv"), row.names = FALSE)

  # The final test rows have played no part in choosing the model.
  winner <- comparison$Model[1]
  best_model <- models[[winner]]
  file.copy(paste0("models/", task, "_", winner, ".rds"),
            paste0("models/", task, ".rds"), overwrite = TRUE)
  inputs <- testing[, names(testing) != "Result"]
  actual <- testing$Result
  predicted <- predict(best_model, newdata = inputs)
  print(table(Actual = actual, Predicted = predicted))

  # Compare with always guessing the most common training answer.
  common <- names(which.max(table(training$Result)))
  baseline <- rep(common, length(actual))
  test_scores <- scores(data.frame(obs = actual, pred = predicted), levels(actual))
  base_scores <- scores(data.frame(obs = actual, pred = baseline), levels(actual))
  result <- data.frame(Model = c(winner, "Majority"), rbind(test_scores, base_scores))
  print(result)
  write.csv(result, paste0(prefix, "test.csv"), row.names = FALSE, na = "NA")
  answers <- data.frame(row = rownames(testing), actual, predicted)
  write.csv(answers, paste0(prefix, "answers.csv"), row.names = FALSE)
  capture.output(sessionInfo(), file = "results/session.txt")
}
