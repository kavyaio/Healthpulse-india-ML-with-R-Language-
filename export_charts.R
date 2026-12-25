# Optional export helper. Run after 05_visualizations.R.
# The main file contains the seven graphs for the practical.
# This helper bundles Plotly with an offline HTML presentation.
dir.create("charts", showWarnings = FALSE)
charts <- list(ggplotly(bar), ggplotly(histogram), pie_chart,
               ggplotly(box_plot), plot_ly(z = correlations, type = "heatmap"))
# A line for every state lets visitors choose one without running R.
for (place in sort(unique(covid$state_ut))) {
  rows <- subset(covid, state_ut == place)
  charts[[length(charts) + 1]] <- plot_ly(
    x = rows$month, y = rows$positivity_pct, name = place,
    type = "scatter", mode = "lines+markers")
}
# The same actual values can be compared with three sets of predictions.
for (method in c("multiple", "simple", "baseline")) {
  charts[[length(charts) + 1]] <- plot_ly(
    x = test$positivity_pct, y = test[[method]], type = "scatter",
    mode = "markers", text = paste(test$state_ut, test$month))
}
# Remove internal widget settings. Only traces are needed for the presentation.
as_text <- function(chart) {
  widget <- plotly_build(chart)
  widget$x <- list(data = widget$x$data)
  as.character(plotly_json(widget, jsonedit = FALSE, pretty = FALSE))
}
# Use the bundled Plotly JavaScript file so no internet is needed.
js <- system.file("htmlwidgets/lib/plotlyjs/plotly-latest.min.js", package = "plotly")
stopifnot(nzchar(js))
template <- readLines("presentation.html", encoding = "UTF-8")
content <- c(template, "<script>", readLines(js, warn = FALSE), "</script>",
             "<script>const charts = [", paste(sapply(charts, as_text), collapse = ",\n"),
             "]; start();</script></body></html>")
writeLines(enc2utf8(content), "charts/HealthPulse_Charts.html", useBytes = TRUE)
