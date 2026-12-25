# Run from the HealthPulse project root after connecting your shinyapps.io account.
# Source this file to check the bundle. Uploading requires a separate command.
app_files <- c(
  "app.R", "index.html", "web_tables.R", "web_charts.R", "runtime_packages.R",
  "www/style.css", "www/app.js",
  "data/HealthPulse_Synthetic.csv", "data/India_COVID_Positivity.csv",
  "data/India_Diabetes_Screening.csv",
  "results/historical_predictions.csv", "results/trend_metrics.csv"
)
for (task in c("diabetes", "covid")) {
  app_files <- c(app_files,
    paste0("models/", task, "_", c("Tree", "Forest", "KNN", "KNN_PCA"), ".rds"),
    paste0("results/", task, "_", c("comparison", "test", "pca", "answers"), ".csv"))
}
missing <- app_files[!file.exists(app_files)]
if (length(missing)) stop("Missing project files: ", paste(missing, collapse = ", "))
source("runtime_packages.R")
message(length(app_files), " files ready. Nothing uploaded yet.")

# Only send the app files listed above. Keep all tokens out of this file.
publish_healthpulse <- function(name = "healthpulse-india", account = NULL) {
  if (!requireNamespace("rsconnect", quietly = TRUE)) stop("Install rsconnect first.")
  accounts <- rsconnect::accounts(server = "shinyapps.io")
  if (nrow(accounts) == 0) stop("Connect your shinyapps.io account in RStudio first.")
  if (is.null(account) && nrow(accounts) > 1) stop("Choose a username with account = 'yourname'.")
  if (is.null(account)) account <- accounts$name[1]
  if (!account %in% accounts$name) stop("Account not found on this computer.")
  rsconnect::deployApp(appDir = ".", appFiles = app_files, appName = name,
    account = account, server = "shinyapps.io", launch.browser = TRUE)
}
