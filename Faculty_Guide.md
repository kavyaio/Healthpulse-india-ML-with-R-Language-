# HealthPulse • Classification practical

**Aim** — Train three algorithms in R with caret, compare them fairly, and check whether PCA helps KNN. All profiles and answers are simulated. Performance measures how well the models learned the generator's patterns. It gives no evidence of medical accuracy.

## Run in RStudio

Extract the project folder, open HealthPulse.Rproj, then run the following lines in the console. The first command is needed only if the packages are missing.

```r
install.packages(c("caret", "rpart", "randomForest", "class"))
source("04_check_models.R")  # Check the models already supplied
source("03_classifiers.R")   # Train again and refresh the results
```

The training script reads the external CSV from data/. Run the whole file using Source. To inspect each step, open it and read the numbered comments. model_helpers.R contains the scoring and saving code. The older scripts 01 and 02 check the data and run a separate regression exercise. The original PRD describes the planned website.

## Explain the code to your faculty

1. **Read the data.** read.csv() loads a table. One row represents a fictional person. The source flag tells us how these records were made.
2. **Separate inputs and output.** The diabetes exercise uses age, BMI, family history, active days, frequent urination and thirst. The COVID exercise uses fever, cough, sore throat, headache and fatigue. Each has its own answer column called Result. factor() tells R that Result contains categories. We never give the model the other answer.
3. **Partition the rows.** set.seed(123) makes the random selection repeatable. createDataPartition() samples each class separately so both groups have similar class proportions. R rounds up within each class. Each exercise has 2,401 training rows and 599 test rows. The row numbers can differ between tasks.
4. **Practise five times.** createFolds() divides training data into five parts. Train on four and check on the fifth. Rotate until every part has been checked. Use the same groups for every algorithm. trainControl() gives these rules to train().
5. **Build a tree.** A tree asks questions about the inputs and follows branches to a label. A smaller cp allows more branches.
6. **Build a forest.** Each of 200 trees votes for a label. mtry controls how many randomly chosen inputs each tree can consider at a split. It does not control the number of trees.
7. **Find neighbours.** KNN uses the answers of similar training examples. k = 11 means looking at the eleven closest examples, with possible extra neighbours at equal distances. Centering subtracts each column's mean. Scaling divides by its standard deviation. This keeps distance comparisons fair.
8. **Try PCA.** Principal component analysis creates combinations of the original inputs. caret learns these combinations on the training portion of each fold. It retains enough components to keep at least 95% of input variation. PCA does not split rows or use the answers. We compare KNN with and without it because KNN uses distances. The trees keep the original columns.
9. **Choose by validation F1.** Result ~ . means predict Result from all other columns in the prepared table. train() tries three settings per candidate. The best mean F1 wins. Equal F1 goes to higher recall, then the simpler pipeline.
10. **Test and save.** predict() gives labels for unseen examples. saveRDS() stores the trained object and readRDS() loads it later. Only the selected model per task gets a final test score. Running 04 checks the saved answers without selecting a different model.

## Five-fold validation results

Each row shows the mean performance at that candidate's best setting. Scores are percentages.

| Task | Model | Setting | Accuracy | Precision | Recall | F1 |
|---|---|---|---:|---:|---:|---:|
| Diabetes | Decision Tree | cp 0.001 | 74.47 | 58.23 | 49.64 | 53.36 |
| Diabetes | Random Forest | mtry 2 | 77.72 | 68.71 | 45.41 | 54.41 |
| Diabetes | KNN | k 11 | 77.64 | 66.65 | 48.94 | 56.33 |
| Diabetes | KNN + PCA | k 11 | 77.64 | 66.65 | 48.94 | 56.33 |
| COVID | Decision Tree | cp 0.01 | 76.93 | 70.07 | 64.84 | 67.29 |
| COVID | Random Forest | mtry 3 | 77.01 | 70.23 | 65.19 | 67.53 |
| COVID | KNN | k 21 | 76.59 | 69.44 | 64.86 | 67.00 |
| COVID | KNN + PCA | k 21 | 76.68 | 69.62 | 64.86 | 67.09 |

The final PCA fits retained all 6 diabetes inputs as 6 components and all 5 COVID inputs as 5 components. Keeping every component preserves Euclidean distance mathematically. The tiny COVID score difference is not convincing evidence of improvement. Repeated binary profiles create many ties. Forest and tree scores are also close. These rankings describe this run.

## Final tests

| Exercise | Correct positive | Missed positive | False alarm | Correct negative | Accuracy | Precision | Recall | F1 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Diabetes KNN | 82 | 95 | 43 | 379 | 76.96% | 65.60% | 46.33% | 54.30% |
| COVID Forest | 157 | 63 | 62 | 317 | 79.13% | 71.69% | 71.36% | 71.53% |

### Worked example using diabetes

- Accuracy asks how many total guesses were correct. (82 + 379) / 599 = 76.96%.
- Precision asks how many predicted positives were correct. 82 / (82 + 43) = 65.60%.
- Recall asks how many actual positives were found. 82 / (82 + 95) = 46.33%.
- F1 balances precision and recall. 2 × 82 / (2 × 82 + 43 + 95) = 54.30%.
- Always saying No already gets 70.45% accuracy for diabetes. It finds zero positives. This explains why accuracy alone can mislead. Precision is undefined when there are no positive predictions, so the baseline CSV shows NA.

## Demonstrate one fictional row without retraining

```r
library(caret)
people <- read.csv("data/HealthPulse_Synthetic.csv")
model <- readRDS("models/diabetes.rds")
answers <- read.csv("results/diabetes_answers.csv")
example <- people[answers$row[1], model$coefnames]
print(example)
print(predict(model, newdata = example))
print(answers$actual[1])
```

Use the comparison CSVs to see validation scores, the folds CSVs to inspect each round and the test CSVs to see final scores. The saved models include all candidates and copies of the two winners. The session file records package versions. Results can vary with package versions.
