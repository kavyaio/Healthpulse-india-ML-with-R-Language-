# Run from the HealthPulse project root. No extra packages needed.
people <- read.csv("data/HealthPulse_Synthetic.csv")
covid <- read.csv("data/India_COVID_Positivity.csv")
screening <- read.csv("data/India_Diabetes_Screening.csv")

for (dataset in list(people, covid, screening)) {
  print(head(dataset, 2))
  stopifnot(!anyNA(dataset), !anyDuplicated(dataset))
}
stopifnot(nrow(people) == 3000, ncol(people) == 14,
          all(people$DataSource == "SYNTHETIC_DEMO"),
          all(people$SimulatedDiabetes %in% c("Yes","No")),
          all(people$SimulatedCOVIDTest %in% c("Positive","Negative")),
          all(people$ActiveDaysPerWeek %in% 0:7),
          all(people$Age %in% 18:80), all(people$BMI > 0))
for (col in c(4, 6:12)) stopifnot(all(people[[col]] %in% 0:1))
stopifnot(nrow(covid) == 315, all(table(covid$state_ut, covid$month) == 1),
          length(unique(covid$month)) == 9,
          all(covid$positivity_pct >= 0 & covid$positivity_pct <= 100),
          nrow(screening) == 93, all(table(screening$state_ut,screening$financial_year)==1),
          all(screening$partial_year == (screening$financial_year == "2025-26")))
print(table(people$SimulatedDiabetes, people$SimulatedCOVIDTest))
cat("All three files passed the checks. Class labels are simulated.\n")
