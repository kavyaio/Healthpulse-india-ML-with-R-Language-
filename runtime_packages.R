# The saved RDS models rely on these packages. List them explicitly so
# the deployment scanner sees them even when we skip the training scripts.
stopifnot(
  requireNamespace("shiny", quietly = TRUE),
  requireNamespace("plotly", quietly = TRUE),
  requireNamespace("ggplot2", quietly = TRUE),
  requireNamespace("caret", quietly = TRUE),
  requireNamespace("rpart", quietly = TRUE),
  requireNamespace("randomForest", quietly = TRUE),
  requireNamespace("class", quietly = TRUE)
)
