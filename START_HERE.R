# Open HealthPulse.Rproj in RStudio. Open this file and click Source.
# The first run needs internet to install any missing R packages.
packages <- c("shiny", "ggplot2", "plotly", "caret", "rpart", "randomForest", "class")
missing_packages <- setdiff(packages, rownames(installed.packages()))
if (length(missing_packages) > 0) {
  install.packages(missing_packages, repos = "https://cloud.r-project.org")
}

# Open a local website in your browser. Stop the R process to close it.
shiny::runApp(".", launch.browser = TRUE)
