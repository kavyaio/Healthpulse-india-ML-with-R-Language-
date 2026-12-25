# HealthPulse | Seven graphs in R

Open charts/HealthPulse_Charts.html in a browser for the offline presentation. Select a graph, hover over its values or expand View the numbers. The last two graphs have dropdowns. Screenshots 01–07 are ready for slides.

## Run the practical

Open HealthPulse.Rproj in RStudio. Install ggplot2 and plotly once if needed. Open 05_visualizations.R and run each numbered section after loading the packages and CSVs at the top. The pie chart opens in Viewer. Use the arrows in Plots to revisit the other six. No model retraining is needed.

```r
install.packages(c("ggplot2", "plotly"))
source("05_visualizations.R")
```

The optional export_charts.R helper and presentation.html package the graphs into a browser presentation. Run source("export_charts.R") after the main script to rebuild it with the supplied data. Speaker notes and default screenshots describe this specific dataset.

## Suggested introduction

“I used ggplot2 and Plotly to answer seven questions. The first five graphs explain the 3,000 simulated profiles. The last two use historical COVID test positivity from the Indian government and our regression results.”

## Walk through each graph

1. **Bar chart. How many profiles have each diabetes label?** geom_bar counts rows in separate categories. The two bars represent 2,114 No and 886 Yes labels. The groups are unequal, so I check recall and F1 alongside accuracy.
2. **Histogram. How are the ages spread?** geom_histogram groups numbers into equal intervals. My bars touch because the intervals are continuous. The tallest bar contains 355 profiles aged 39–45. The counts are similar across groups.
3. **Pie chart. What share has each COVID label?** table counts each label, then Plotly divides each count by 3,000. There are 1,102 positives (36.73%) and 1,898 negatives (63.27%). Those are input dataset labels, not classifier accuracy.
4. **Box plot. How does age differ between diabetes groups?** The box runs from the 25th to the 75th percentile. The line inside is the median. The medians are 45 for No and 58.5 for Yes. The groups overlap, so age alone cannot separate them.
5. **Heatmap. Which symptoms occur together?** I coded absence as zero and presence as one. cor computes pairwise correlations and geom_tile colours the cells. Read a row and column together. Each symptom has a correlation of 1 with itself. Among different symptoms, fever and cough have the largest correlation, about 0.25. This is a weak association and does not show cause.
6. **Line chart. How did the rate change?** The x-axis gives the month and the y-axis gives the percentage of tests that were positive. Gujarat peaked at 10.4% in July 2020 and reached 2.3% in January 2021, a fall of 8.1 percentage points. These are historical results for tests, not a measure of the current population.
7. **Regression plot. How close were the forecasts?** The x-axis is the actual rate and the y-axis is the prediction. Each point represents one state or union territory in one test month. The dashed line means perfect agreement. For Gujarat in January 2021, multiple regression predicted 6.18% against 2.30% observed, an overestimate of 3.88 percentage points. Across all 70 observations the previous-month baseline had the smallest mean absolute error, 2.39 points versus 4.18 for multiple regression and 4.37 for simple regression.

## Quick viva answers

- ggplot chooses the data. aes connects columns to axes or colours. A geom draws the marks. labs names the axes. A theme controls appearance.
- A bar chart counts categories. A histogram counts numerical intervals.
- The median is the middle value after sorting. It is less sensitive to extreme values than the mean.
- The dashed line is y = x, an equality reference. It is not a fitted trend line.
- Lower MAE means predictions were closer on average on the same test data. The short historical test cannot establish future performance.
