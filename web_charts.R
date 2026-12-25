# Seven graphs for the website. See 05_visualizations.R for the classroom version.
teal <- "#057e72"
blue <- "#4162b8"

# Remove the extra toolbar and use the same font for each graph.
finish <- function(p) {
  p <- layout(p, font = list(family = "Arial", color = "#35536a"), showlegend = FALSE)
  # Modern browsers already support typed arrays.
  p$dependencies <- Filter(function(dep) dep$name != "typedarray", p$dependencies)
  config(p, displayModeBar = FALSE, scrollZoom = FALSE)
}

# Monthly positivity appears on both the overview and the charts page.
trend_plot <- function(rows) {
  months <- format(as.Date(paste0(rows$month, "-01")), "%b")
  p <- plot_ly(x = months, y = rows$positivity_pct, type = "scatter",
               mode = "lines+markers", fill = "tozeroy", fillcolor = "rgba(9,155,136,0.09)",
               line = list(color = teal, width = 3),
               marker = list(size = 8, color = "white", line = list(width = 2, color = teal)),
               hovertemplate = "%{x} · %{y:.1f}%<extra></extra>")
  p <- layout(p, margin = list(l = 48, r = 20, t = 18, b = 40),
              xaxis = list(title = "", showgrid = FALSE, fixedrange = TRUE,
                           categoryorder = "array", categoryarray = months),
              yaxis = list(title = "", ticksuffix = "%", gridcolor = "#e3ecee",
                           rangemode = "tozero", fixedrange = TRUE))
  finish(p)
}

# Choose the data. Government percentages are already on a 0 to 100 scale.
chart_data <- function(graph, place, method) {
  if (graph == "bar") return(as.data.frame(table(Label = people$SimulatedDiabetes)))
  if (graph == "hist") return(data.frame(Age = people$Age))
  if (graph == "pie") return(as.data.frame(table(Label = people$SimulatedCOVIDTest)))
  if (graph == "box") return(data.frame(Label = people$SimulatedDiabetes, Age = people$Age))
  if (graph == "heat") {
    symptoms <- people[, c("Fever","Cough","SoreThroat","Headache","Fatigue")]
    names(symptoms)[3] <- "Sore throat"
    return(round(cor(symptoms), 2))
  }
  if (graph == "line") return(subset(rates, state_ut == place))
  req(method %in% c("simple","multiple","baseline"))
  data.frame(State = forecasts$state_ut, Month = forecasts$month,
             Actual = forecasts$positivity_pct, Predicted = round(forecasts[[method]], 4))
}

draw_chart <- function(graph, d) {
  # Draw each website graph directly in Plotly to avoid a conversion step.
  if (graph == "bar") {
    p <- plot_ly(x = as.character(d$Label), y = d$Freq, type = "bar",
                 marker = list(color = teal))
    p <- layout(p, xaxis = list(title = "Diabetes label"), yaxis = list(title = "Profiles"))
    return(finish(p))
  }
  if (graph == "hist") {
    # Each bar spans seven ages. The first includes ages 18 through 24.
    p <- plot_ly(x = d$Age, type = "histogram", marker = list(color = blue),
                 xbins = list(start = 18, end = 81, size = 7))
    p <- layout(p, bargap = 0.02, xaxis = list(title = "Age in years", tick0 = 18, dtick = 7),
                yaxis = list(title = "Profiles"))
    return(finish(p))
  }
  if (graph == "box") {
    # Each group gets its own box showing the spread of ages.
    p <- plot_ly(x = as.character(d$Label), y = d$Age, type = "box",
                 fillcolor = "#b9e5dd", line = list(color = teal))
    p <- layout(p, xaxis = list(title = "Diabetes label"), yaxis = list(title = "Age in years"))
    return(finish(p))
  }
  if (graph == "pie") {
    p <- plot_ly(d, labels = ~Label, values = ~Freq, type = "pie", sort = FALSE,
                 marker = list(colors = c(blue, teal)), textinfo = "label+percent",
                 textposition = "inside", textfont = list(color = "white"))
    return(finish(p))
  }
  if (graph == "heat") {
    p <- plot_ly(z = d, x = colnames(d), y = rownames(d), type = "heatmap",
                 colors = c("#f4a261", "#f6fafc", "#6ac7b4"), zmin = -1, zmax = 1,
                 texttemplate = "%{z:.2f}", showscale = FALSE,
                 hovertemplate = "%{x} and %{y} · %{z:.2f}<extra></extra>")
    return(finish(layout(p, xaxis = list(automargin = TRUE, tickangle = -40),
                         yaxis = list(automargin = TRUE, autorange = "reversed"))))
  }
  if (graph == "line") return(trend_plot(d))
  if (graph == "reg") {
    p <- plot_ly(d, x = ~Actual, y = ~Predicted, type = "scatter", mode = "markers",
                 text = ~paste(State, Month), marker = list(size = 9, color = blue, opacity = 0.75),
                 hovertemplate = "%{text}<br>Actual %{x}%<br>Prediction %{y:.2f}%<extra></extra>")
    limit <- ceiling(max(d$Actual, d$Predicted)) + 1
    p <- layout(p, xaxis = list(title = "Actual (%)", range = c(0,limit)),
                yaxis = list(title = "Predicted (%)", range = c(0,limit)),
                shapes = list(list(type = "line", x0 = 0, y0 = 0, x1 = limit, y1 = limit,
                                   line = list(dash = "dash", color = "#688092"))))
    return(finish(p))
  }
  stop("Unknown chart selection.")
}

# Give every chart a readable table alternative.
chart_table <- function(graph, d) {
  if (graph == "hist") return(as.data.frame(table(Age = cut(d$Age, seq(18,81,7), right = FALSE))))
  if (graph == "box") return(aggregate(Age ~ Label, d, median))
  if (graph == "heat") return(data.frame(Symptom = rownames(d), d, check.names = FALSE))
  if (graph == "line") return(d[, c("month","positivity_pct")])
  d
}
