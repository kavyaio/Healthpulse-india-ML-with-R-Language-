# HealthPulse India
## Product requirements • version 1.0 • 25 December 2026

**Purpose** — A college project and portfolio demonstration of two ML tasks in R. Students can inspect how classifiers learn simulated labels, then evaluate historical forecasts against Indian government observations. Every result must identify its source, period and limitations.

**Current handoff** — The starter includes three CSVs, an RStudio project, two tested R scripts and regression results. The classification pipeline, Shiny interface and charts below are implementation requirements. No clinical use, live forecasts, treatment guidance, login or database.

## 1. Start here

1. Extract the ZIP. Open HealthPulse.Rproj in RStudio. Run `source("01_check_data.R")` in the console. Expect three previews, a cross-tabulation and a success message.
2. Run `source("02_trends.R")`. It checks the files, fits two regressions and refreshes the results folder. These steps use base R only.
3. Open the same HealthPulse folder in VS Code or Antigravity. Keep the working directory at the project root. Use the instruction at the end of this document to implement the remaining work.
4. For the website phase install missing packages once in R with `install.packages(c("caret","rpart","randomForest","class","ggplot2","plotly","shiny"))`. After implementation run `source("03_classifiers.R")` and then `shiny::runApp(".")`.

## 2. Data contract

Keep the supplied CSVs unchanged. Never join government totals to individual profiles. Never infer a person's label from a region. Exclude source flags and both labels from all predictor lists.

| File in data/ | Unit and size | Permitted use |
|---|---|---|
| HealthPulse_Synthetic.csv | 3,000 simulated profiles, 14 columns | Two independent classification exercises |
| India_COVID_Positivity.csv | 35 states/UTs × 9 months, May 2020–January 2021 | Historical positivity in percent, already on a 0–100 scale |
| India_Diabetes_Screening.csv | 31 states/UTs × 3 financial years | Compare screened, diagnosed and under-treatment counts. FY 2025–26 is partial. |

The government files were transcribed from [Lok Sabha question 2014, Annexure I](https://sansad.in/getFile/loksabhaquestions/annex/175/AU2014.pdf?source=pqals) and [Rajya Sabha question 270, annexure](https://sansad.in/getFile/annex/269/AU270_OrDK5V.pdf?source=pqars). Exclude national totals from state comparisons. Preserve reported counts even when treatment exceeds diagnosis. Show partial-year data only on request, clearly marked. Two complete years cannot support a reliable diabetes trend model.

## 3. User experience

Use R Shiny for the server and UI bindings. Use HTML, CSS and vanilla JavaScript for presentation. Use only ggplot2 and Plotly for plots. No Node.js, Express or Python. Keep the interface responsive with navy headings, teal highlights, high contrast, persistent text labels, keyboard operation and readable tables on small screens.

| Screen | What the visitor does | Expected result |
|---|---|---|
| Overview | Choose a simulated exercise or historical analysis | Separate source labels and data dates. Show record counts and shortcuts. |
| Classification lab | Choose diabetes or COVID, load a fictional example or edit fields, then run the model | Show simulated class, selected algorithm and a reset control. Clear old output whenever the inputs change. |
| Government trends | Choose state/UT, dataset and period | Display the matching observations and units. For COVID show test predictions only for December 2020 and January 2021. |
| Model comparison | Select task and algorithm | Show evaluation rows, fold settings, model inputs and a plain-language explanation of errors. |
| Data and methods | Inspect sample rows, definitions and links | Identify which records were generated and which came from government tables. |

Place this message beside the form and result — **“Fictional profiles only. This model learned simulated labels. It cannot diagnose illness or determine your test result.”** Never ask for identity, contact details or real medical records. Keep input in the current session only. Do not save it in logs, browser storage or external services. Show a clear unavailable state if a model file is missing. Never substitute a fabricated prediction.

## 4. Classification requirements

| Exercise | Exact predictor columns | Target | Positive class |
|---|---|---|---|
| Diabetes | Age, BMI, FamilyHistoryDiabetes, ActiveDaysPerWeek, FrequentUrination, ExcessiveThirst | SimulatedDiabetes | Yes |
| COVID | Fever, Cough, SoreThroat, Headache, Fatigue | SimulatedCOVIDTest | Positive |

Use whole years 18–80, BMI 16.0–41.5 and whole active days 0–7 as demonstration bounds. Use explicit Yes/No controls for binary fields, mapped to 1/0. Do not default unanswered questions to No. Validate in R as well as the interface. These limits describe the exercise, not clinical thresholds.

1. Use seed 123 and caret::createDataPartition separately for each target. Stratify approximately 80% training and 20% test. Save split indices. Treat the positive class as the first factor level.
2. Use the same five training folds for all candidates within a task. Compare decision tree, random forest and KNN. Start with three tuning values per algorithm. Record the best settings.
3. Compare scaled KNN with scaled KNN plus PCA. Fit centering, scaling and PCA inside each training fold, retaining 95% of variance. Report retained components in a table. Use original features for the tree models. PCA does not split the data or determine labels.
4. Select by mean validation F1, breaking ties by recall and then simplicity. Use a custom caret summary for F1 with explicit class levels. Report an undefined metric as unavailable. Refit on training records and evaluate the chosen model once on the untouched test partition.
5. Show accuracy, precision, recall, F1, a labelled confusion matrix table and a majority-class comparison. Separate cross-validation results from held-out results. Report counts alongside percentages. Diabetes has 886 Yes labels. COVID has 1,102 Positive labels. Synthetic performance cannot establish real-world accuracy.
6. Save trained pipelines with preprocessing under models/diabetes.rds and models/covid.rds. Load them once at startup. Preserve the feature order and types. Keep cross-validation scores, test metrics, split indices and sessionInfo() in results/.

## 5. Historical regression experiment

For each state/UT, compute the two previous measured monthly rates within that group. Fit on July–November 2020 (175 rows). Test on December 2020 and January 2021 (70 rows). For January use the observed December rate. This evaluates rolling one-month predictions, not a two-month forecast made in November.

| Method | MAE | MSE | RMSE | Test R² |
|---|---:|---:|---:|---:|
| Repeat last month | 2.389 | 12.253 | 3.500 | −0.401 |
| Linear regression, one lag | 4.365 | 20.497 | 4.527 | −1.344 |
| Multiple regression, two lags | 4.182 | 19.183 | 4.380 | −1.194 |

MAE and RMSE are in percentage points. MSE uses squared percentage points. All three have negative test R², meaning their squared errors exceeded those of the held-out mean. The previous-month baseline had the lowest MAE. Show this finding openly. Read full-precision results from the generated CSVs. Do not claim current forecasting ability.

## 6. Allowed visualizations

| Chart | Data and interaction |
|---|---|
| Bar | Simulated class counts by task |
| Histogram | Simulated age distribution |
| Pie | Label proportions for one selected task, with counts |
| Box plot | Simulated age by diabetes label |
| Heatmap | Pairwise correlations of binary synthetic symptom indicators |
| Line | Historical COVID positivity by month and selected state |
| Regression plot | Observed versus predicted test rates with equality line and method selector |

Use only these seven chart types. Every plot needs units, source, accessible text and a table alternative. Keep the national test score distinct from any filtered state view.

## 7. Acceptance and delivery

- Reproduce the supplied data checks and historical metrics from a clean R session. Validate 315 distinct state-month pairs and 93 state-year pairs. Test that Gujarat in January 2021 displays 2.3%.
- Confirm the two training partitions exclude their test rows. Check that neither target enters preprocessing. Reload each RDS and compare its prediction with the original fit on an identical fixture.
- Exercise missing, negative and out-of-range values. Verify reset, task switching, source labels and no persisted form contents. Test at 375 px and 1440 px.
- Provide app.R, 03_classifiers.R, www/style.css, optional www/app.js, fitted models, results, a README, test instructions and a short viva guide. Keep paths relative. Do not deploy or publish automatically.

## 8. Antigravity instruction

Read HealthPulse_PRD.md and inspect the supplied scripts and CSV headers first. Keep the working R scripts and original data intact. Build and test the two classifiers before connecting the Shiny screens. Use the saved model and metric files for every result. Follow the exact chart, privacy, source and technology constraints above. Explain each ML stage in beginner-friendly comments. Run the acceptance checks and report what passed, what failed and what remains untested.
