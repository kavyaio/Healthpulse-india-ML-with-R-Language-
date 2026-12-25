# HealthPulse - two practice exercises with made-up records.
# Open HealthPulse.Rproj and click Source to run this whole file.
# Run the next line once if the packages are missing.
# install.packages(c("caret", "rpart", "randomForest", "class"))

library(caret)
library(rpart)
library(randomForest)

# This file contains the scoring and file-saving steps.
source("model_helpers.R")

# 1. Read the CSV. Each row is one fictional person.
people <- read.csv("data/HealthPulse_Synthetic.csv")
print(head(people, 3))
stopifnot(all(people$DataSource == "SYNTHETIC_DEMO"), !anyNA(people))

# 2. Choose the input columns and the answer for each exercise.
# The first level is the class we want to detect.
diabetes <- people[, c("Age", "BMI", "FamilyHistoryDiabetes",
                       "ActiveDaysPerWeek", "FrequentUrination", "ExcessiveThirst")]
diabetes$Result <- factor(people$SimulatedDiabetes, levels = c("Yes", "No"))

covid <- people[, c("Fever", "Cough", "SoreThroat", "Headache", "Fatigue")]
covid$Result <- factor(people$SimulatedCOVIDTest, levels = c("Positive", "Negative"))

# Use the same steps twice so we do not have to copy all the code.
run_models <- function(data, task) {
  # 3. Keep about 80% for training and 20% for the final test.
  # Setting the seed lets us repeat the same random split.
  set.seed(123)
  rows <- createDataPartition(data$Result, p = 0.8, list = FALSE)
  rows <- as.vector(rows)
  training <- data[rows, ]
  testing <- data[-rows, ]
  print(table(training$Result))

  # 4. Split the training rows into five groups.
  # Each group gets one turn as the practice test.
  # Every model uses the same five groups for a fair comparison.
  folds <- createFolds(training$Result, k = 5, returnTrain = TRUE)
  control <- trainControl(method = "cv", number = 5, index = folds,
                          summaryFunction = scores, allowParallel = FALSE)

  # 5. Decision Tree asks a series of questions.
  # cp controls how easily the tree can add branches.
  tree <- train(Result ~ ., data = training, method = "rpart",
                trControl = control, metric = "F1",
                tuneGrid = data.frame(cp = c(0.001, 0.01, 0.03)))

  # 6. Random Forest combines the votes of 200 trees.
  # mtry is how many inputs a tree considers at each split.
  forest <- train(Result ~ ., data = training, method = "rf",
                  trControl = control, metric = "F1", ntree = 200,
                  tuneGrid = data.frame(mtry = c(1, 2, 3)))

  # 7. KNN looks at the nearest examples and takes a vote.
  # Scaling keeps a large number like age from dominating distance.
  neighbors <- data.frame(k = c(5, 11, 21))
  knn <- train(Result ~ ., data = training, method = "knn",
               trControl = control, metric = "F1", tuneGrid = neighbors,
               preProcess = c("center", "scale"))

  # 8. Repeat KNN with PCA. PCA combines inputs into new columns.
  # caret learns PCA inside each fold and keeps at least 95% of variation.
  knn_pca <- train(Result ~ ., data = training, method = "knn",
                   trControl = control, metric = "F1", tuneGrid = neighbors,
                   preProcess = c("center", "scale", "pca"))

  # 9. Compare practice scores first. Test only the winning model.
  models <- list(Tree = tree, Forest = forest, KNN = knn, KNN_PCA = knn_pca)
  report_results(models, task, rows, training, testing)
}

# 10. Train all three algorithms for both exercises.
run_models(diabetes, "diabetes")
run_models(covid, "covid")
