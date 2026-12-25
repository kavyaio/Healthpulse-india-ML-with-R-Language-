# Historical one-month-ahead exercise. Use measured prior values for each month.
source("01_check_data.R")
covid <- covid[order(covid$state_ut, covid$month), ]
stopifnot(identical(unique(covid$month), format(seq(as.Date("2020-05-01"),
          as.Date("2021-01-01"), by = "month"), "%Y-%m")))

# Shift each state's series separately so one state never inherits another's data.
covid$last <- with(covid, ave(positivity_pct, state_ut,
                              FUN = function(x) c(NA, head(x, -1))))
covid$earlier <- with(covid, ave(positivity_pct, state_ut,
                                 FUN = function(x) c(NA, NA, head(x, -2))))
rows <- na.omit(covid)
train <- subset(rows, month <= "2020-11")
test <- subset(rows, month > "2020-11")
stopifnot(nrow(train) == 175, nrow(test) == 70)

simple <- lm(positivity_pct ~ last, data = train)
multiple <- lm(positivity_pct ~ last + earlier, data = train)
test$baseline <- test$last
test$simple <- predict(simple, test)
test$multiple <- predict(multiple, test)

# Compare both models with repeating the previous month's value.
score <- function(prediction) {
  error <- test$positivity_pct - prediction
  c(MAE = mean(abs(error)), MSE = mean(error^2), RMSE = sqrt(mean(error^2)),
    R2 = 1 - sum(error^2) / sum((test$positivity_pct - mean(test$positivity_pct))^2))
}
metrics <- t(sapply(test[c("baseline","simple","multiple")], score))
print(round(metrics, 3))
dir.create("results",showWarnings = FALSE)
write.csv(test, "results/historical_predictions.csv",row.names = FALSE)
write.csv(data.frame(method = rownames(metrics), metrics), "results/trend_metrics.csv",row.names = FALSE)
