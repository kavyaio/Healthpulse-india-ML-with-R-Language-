# HealthPulse - seven graphs
# Open HealthPulse.Rproj. Run the whole file with Source.
# If needed, run this once in the console.
# install.packages(c("ggplot2", "plotly"))

library(ggplot2)
library(plotly)

# The first five graphs use fictional profiles.
# The last two use government data and our saved regression results.
people <- read.csv("data/HealthPulse_Synthetic.csv")
covid <- read.csv("data/India_COVID_Positivity.csv")
test <- read.csv("results/historical_predictions.csv")

# Use the same colours and style throughout.
teal <- "#087F78"
blue <- "#345CAB"
style <- theme_minimal(base_size = 14)

# 1. Bar chart - count each diabetes label.
# geom_bar counts the rows in each category for us.
bar <- ggplot(people, aes(x = SimulatedDiabetes)) +
  geom_bar(fill = teal, width = 0.55) +
  labs(title = "Simulated diabetes labels", x = "Diabetes label", y = "Profiles") +
  style
print(bar)

# 2. Histogram - group ages into equal intervals.
# The first group starts at 18 and ends just before 25.
histogram <- ggplot(people, aes(x = Age)) +
  geom_histogram(binwidth = 7, boundary = 18, closed = "left",
                 fill = blue, colour = "white") +
  scale_x_continuous(breaks = seq(18, 81, 7)) +
  labs(title = "Ages of fictional people", x = "Age in years", y = "Profiles") +
  style
print(histogram)

# 3. Pie chart - show each COVID label as part of the total.
# table counts the labels. Plotly calculates each percentage.
counts <- table(people$SimulatedCOVIDTest)
pie_chart <- plot_ly(labels = names(counts), values = as.numeric(counts),
                     type = "pie", textinfo = "label+percent", sort = FALSE,
                     marker = list(colors = c(blue, teal)))
pie_chart <- layout(pie_chart, title = "Simulated COVID test labels", showlegend = FALSE)
if (interactive()) print(pie_chart)

# 4. Box plot - compare the ages in the two diabetes groups.
# The line inside a box is the median. The box contains the middle 50%.
box_plot <- ggplot(people, aes(x = SimulatedDiabetes, y = Age)) +
  geom_boxplot(fill = "#B7E6DF", colour = teal, width = 0.5) +
  labs(title = "Age by simulated diabetes label", x = "Diabetes label", y = "Age in years") +
  style
print(box_plot)

# 5. Heatmap - compare pairs of simulated symptoms.
# A 1 means the symptom is present. A 0 means it is absent.
symptoms <- people[, c("Fever", "Cough", "SoreThroat", "Headache", "Fatigue")]
names(symptoms)[3] <- "Sore throat"
correlations <- round(cor(symptoms), 2)
# Put one pair and its correlation on each row.
pairs_table <- as.data.frame(as.table(correlations))
names(pairs_table) <- c("First", "Second", "Value")
heatmap_plot <- ggplot(pairs_table, aes(x = First, y = Second, fill = Value)) +
  geom_tile(colour = "white") +
  geom_text(aes(label = Value)) +
  scale_fill_gradient2(low = "#EA9465", mid = "#F6FAFB", high = "#53B9AE",
                       midpoint = 0, limits = c(-1, 1)) +
  labs(title = "Simulated symptom correlations", x = NULL, y = NULL, fill = "Correlation") +
  style
print(heatmap_plot)

# 6. Line chart - follow one state's positivity rate over time.
# Change Gujarat to another state name in the CSV to explore its trend.
state_name <- "Gujarat"
state_data <- subset(covid, state_ut == state_name)
state_data$date <- as.Date(paste0(state_data$month, "-01"))
line_chart <- ggplot(state_data, aes(x = date, y = positivity_pct)) +
  geom_line(colour = teal, linewidth = 1) +
  geom_point(colour = teal, size = 3) +
  scale_x_date(date_breaks = "1 month", date_labels = "%b\n%Y") +
  labs(title = paste(state_name, "COVID test positivity"), x = "Month", y = "Positive tests (%)") +
  style
print(line_chart)

# 7. Regression plot - compare actual values with saved predictions.
# A point on the dashed line is an exact prediction.
# Above the line means the model predicted too high.
regression <- ggplot(test, aes(x = positivity_pct, y = multiple)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "#526780") +
  geom_point(colour = blue, size = 3, alpha = 0.7) +
  coord_equal(xlim = c(0, 16), ylim = c(0, 16)) +
  labs(title = "Multiple regression | Dec 2020 and Jan 2021",
       x = "Actual positivity (%)", y = "Predicted positivity (%)") +
  style
print(regression)

# Optional: rebuild the interactive presentation from these graphs.
# source("export_charts.R")
