# HealthPulse India

[![Live Demo](https://img.shields.io/badge/Live_Demo-Open_Website-00897B?style=for-the-badge&logo=posit&logoColor=white)](https://01a2ae1b-aaf8-f31f-8b22-119ab100b8b0.share.connect.posit.cloud/)

**An interactive R Shiny lab for comparing classifiers and evaluating historical forecasts.**

[Run locally](#run-locally) · [Model results](#model-results) · [Data sources](#data-sources) · [Publish the app](DEPLOY.md)

![HealthPulse dashboard showing Gujarat's historical test positivity and the two classifiers](docs/images/overview.png)

HealthPulse lets you change a fictional profile, switch between trained models and see how their answers differ. A second exercise uses historical Indian government data to ask whether regression beats a simple forecast.

> **Educational use only.** Both classifiers learned generated labels. They cannot diagnose illness or predict an individual's actual test result. Use fictional inputs only. The historical government tables describe regions and are kept separate from the profiles.

## Explore the app

| Prediction lab | Interactive charts |
|---|---|
| ![Fictional diabetes profile with the KNN classifier selected](docs/images/lab.png) | ![Pairwise correlations between five simulated symptoms](docs/images/charts.png) |

- **Prediction lab** — Try Decision Tree, Random Forest, KNN or KNN with PCA on the same example. Both tasks ship with saved models.
- **Chart explorer** — Explore seven charts, from summary counts to actual versus predicted positivity, with accessible data tables.
- **Model comparison** — Inspect five-fold validation scores, the final confusion matrices and the regression errors.
- **Data library** — Filter the government tables by region, toggle partial-year records and export a CSV.

## Run locally

Use R and RStudio Desktop. The supplied models were trained using R 4.5.0. The app uses Shiny, caret, rpart, randomForest, class, ggplot2 and Plotly.

1. Clone the repository or download and extract the project ZIP.
2. Open **HealthPulse.Rproj** in RStudio.
3. Open **START_HERE.R** and click **Source**. The first run installs missing packages and needs internet access.

For later runs, use the R console from the repository root.

```r
shiny::runApp(".", launch.browser = TRUE)
```

Keep the R process running. The server fills in the HTML template and handles predictions. Opening index.html by itself will not start the app.

**Try it** — Open Prediction lab, choose Diabetes, load the example and run KNN. Change the model while keeping the same inputs. Then open Models and check how many positive examples the chosen model missed.

## Model results

For each task, caret created a stratified split of 2,401 training and 599 test profiles. Candidates shared five validation folds within each task. KNN scaling and optional PCA were learned inside each training fold. Selection used mean validation F1, followed by recall and simplicity. Only the winner was evaluated on the held-out test set.

| Simulated task | Selected model | Accuracy | Precision | Recall | F1 |
|---|---|---:|---:|---:|---:|
| Diabetes | KNN, k = 11 | 76.96% | 65.60% | 46.33% | 54.30% |
| COVID-19 | Random Forest, 200 trees | 79.13% | 71.69% | 71.36% | 71.53% |

**Why recall matters.** The diabetes classifier missed 95 of 177 positive profiles. A model that always predicted the majority label would already achieve 70.45% accuracy. PCA retained all six diabetes components and all five COVID components at the 95% variance threshold.

### Historical regression

The national experiment uses one- and two-month lags calculated separately for each state or union territory. Models trained on July–November 2020 and were evaluated on 70 state-month observations in December 2020 and January 2021. Each prediction uses prior observed values.

| Method | MAE | MSE | RMSE | Test R² |
|---|---:|---:|---:|---:|
| Repeat previous month | 2.389 | 12.253 | 3.500 | −0.401 |
| Simple linear regression | 4.365 | 20.497 | 4.527 | −1.344 |
| Multiple linear regression | 4.182 | 19.183 | 4.380 | −1.194 |

The previous-month baseline had the smallest error. MAE and RMSE are measured in percentage points and MSE in squared percentage points. These historical results do not establish present-day forecasting ability.

## Data sources

| Dataset | Coverage | Provenance |
|---|---|---|
| [Simulated profiles](data/HealthPulse_Synthetic.csv) | 3,000 rows | Generated for this project using [a fixed seed](docs/generate_profiles.R). No real patient records. |
| [COVID test positivity](data/India_COVID_Positivity.csv) | 35 states and UTs, May 2020–January 2021 | [Ministry of Health and Family Welfare, Lok Sabha question 2014, Annexure I](https://sansad.in/getFile/loksabhaquestions/annex/175/AU2014.pdf?source=pqals) |
| [Diabetes screening](data/India_Diabetes_Screening.csv) | 31 states and UTs, FY 2023–24 to FY 2025–26 | [Ministry of Health and Family Welfare, Rajya Sabha question 270, annexure](https://sansad.in/getFile/annex/269/AU270_OrDK5V.pdf?source=pqars). The final year is partial. |

The government CSVs are extracts of the published tables. The app uses reported counts as supplied. Screening activity is not a population prevalence estimate.

## Project map

| Path | Responsibility |
|---|---|
| [app.R](app.R) | Shiny server, input validation, prediction and CSV downloads |
| [index.html](index.html) and [www](www) | HTML template, CSS and JavaScript |
| [web_charts.R](web_charts.R) and [web_tables.R](web_tables.R) | Interactive charts and performance tables |
| [models](models) and [results](results) | Saved caret fits, split indices, test predictions and evaluation scores |
| [Faculty guide](Faculty_Guide.md) and [visualization guide](Visualization_Guide.md) | Code walkthrough and graph interpretation |
| [Deployment guide](DEPLOY.md) | GitHub publishing, shinyapps.io setup and verification |

## Verify or reproduce

Stop Shiny and run these checks from the project root. The saved models let you verify results without retraining.

```r
source("01_check_data.R")
source("04_check_models.R")
source("06_test_website.R")
```

For a new experiment, run [02_trends.R](02_trends.R) and [03_classifiers.R](03_classifiers.R) in a separate copy. They replace model and result files. Read [05_visualizations.R](05_visualizations.R) for the seven classroom plots. The [training environment](results/session.txt) records the original package versions.

---

**Kavya Patel** · Information Technology, Parul University · [GitHub](https://github.com/kavyaio)
