
# Predicting Survival in Children with Acute Lymphoblastic Leukemia

**DS 5110 — Essentials in Data Science | Fall 2026 | Northeastern University**

**Authors:** Jonathan Buwembo, Priamos Koumas, Shang-Yun Hsieh, Uriel Olayinka, Vivian Onyejiaka

**Technologies:** R, Random Forest, Logistic Regression, Lasso Regression, Survival Analysis, Machine Learning, GitHub Actions, `testthat`, `renv`

---

## Project Overview

This project investigates the prediction of survival outcomes in children diagnosed with Acute Lymphoblastic Leukemia (ALL), using clinical information from the National Cancer Institute's TARGET dataset.

The primary research objective is to determine whether characteristics recorded at diagnosis, early treatment response during the first month of treatment, or both combined provide the strongest predictive information about patient outcomes.

Originally developed as a team research project for DS 5110 at Northeastern University, the repository is being extended with reproducible machine learning pipelines, automated testing, continuous integration, and a Python implementation.

> **Disclaimer:** This is a retrospective machine learning research project intended for educational purposes. Its models are not clinically validated and must not be used to make medical decisions.

---

## Abstract

Acute lymphoblastic leukemia (ALL) is the most common cancer among children. This research examines which types of patient information are most useful for predicting mortality.

We investigated three categories of information:

1. **Baseline characteristics:** Patient information available at diagnosis.
2. **Early treatment response:** Clinical measurements collected during approximately the first month of treatment.
3. **Combined characteristics:** Baseline information and early treatment response considered together.

The study uses data from approximately 1,500 pediatric patients participating in the National Cancer Institute's TARGET study.

We applied multiple statistical and machine learning approaches, including logistic regression, Lasso-regularized regression, Random Forest, and survival analysis.

Models were evaluated on held-out patients using five-fold cross-validation to reduce the risk of evaluating models on the same observations used for training.

Overall, baseline information demonstrated stronger predictive performance than early treatment response alone in the project's comparisons. Combining both sources of information provided additional predictive value, with the Random Forest combined model achieving the highest observed ROC-AUC among its three feature sets.

These findings suggest that patient characteristics available at diagnosis contain important prognostic information, while early treatment measurements may provide complementary predictive signals. However, the models were not sufficiently validated or accurate for independent clinical use.

---

## Research Questions

Our research focuses on three primary questions:

1. How accurately can baseline patient characteristics predict survival outcomes in children with ALL?
2. How well can early treatment response predict patient outcomes?
3. Does combining baseline information and early treatment response improve predictive performance compared with using either independently?

We also examined relationships between patient characteristics and survival using statistical and survival analysis methods.

---

## Dataset

### Data Source

The study uses the **Therapeutically Applicable Research to Generate Effective Treatments (TARGET)** dataset, an initiative of the National Cancer Institute.

The dataset contains clinical and treatment-related information from pediatric patients with Acute Lymphoblastic Leukemia.

**Source:** [TARGET ALL data through cBioPortal](https://www.cbioportal.org/study/summary?id=all_phase2_target_2018_pub)

### Dataset Characteristics

| Characteristic | Value |
|---|---|
| Clinical domain | Pediatric Acute Lymphoblastic Leukemia |
| Patients with known survival outcomes | 1,541 |
| Complete-case modeling cohort | 1,489 |
| Predictor variables | 11 |
| Target variable | Survival status |
| Classification labels | Living / Deceased |
| Cross-validation | 5 outcome-stratified folds |

The complete-case modeling cohort contains 1,489 patients after filtering for the availability of the selected predictors.

Because complete-case filtering excluded patients with different observed mortality proportions, results may be affected by selection bias.

### Target Variable

The classification outcome is encoded as:

- `0` — Living
- `1` — Deceased

This outcome represents recorded survival status rather than a prediction of survival at a fixed future time point.

---

## Feature Sets

To evaluate which categories of information are most informative, we organized the predictors into three feature sets.

### 1. Baseline Characteristics

Clinical and demographic information available at diagnosis:

- Age
- Sex
- Race
- Ethnicity
- White blood cell count (WBC)
- Cell origin (B-cell or T-cell)
- Central nervous system status (CNS)
- BCR-ABL1 status

### 2. Early Treatment Response

Measurements collected during early treatment:

- Day 8 blast percentage
- Day 29 blast percentage
- Day 29 minimal residual disease (MRD)

### 3. Combined Characteristics

All 11 predictors from the baseline and early treatment response feature sets.

Using these three configurations makes it possible to investigate the additional predictive information associated with early treatment response.

**Important:** Early treatment response measurements are not available at initial diagnosis. Models using these features represent a different prediction time point from baseline-only models.

---

## Modeling Approaches

The original research included multiple statistical and machine learning methods.

### Logistic Regression

Logistic regression was used to model the relationship between patient characteristics and the probability of a recorded death outcome.

It provides an interpretable benchmark for comparison with more complex models.

### Lasso-Regularized Logistic Regression

Lasso regression introduces an L1 regularization penalty to reduce model complexity and shrink selected coefficients.

This provides an additional comparison against standard logistic regression.

### Random Forest

Random Forest was used to capture potentially nonlinear relationships and interactions between clinical predictors.

The R implementation uses the `ranger` package and includes:

- 500 decision trees
- Probability-based classification
- Five-fold cross-validation
- Permutation-based feature importance
- Out-of-fold predictions
- Multiple classification evaluation metrics

The reusable training implementation supports all three feature sets.

### Survival Analysis

Survival analysis was used to investigate patient survival outcomes while accounting for follow-up time and censoring.

Methods include:

- Kaplan–Meier survival estimation
- Log-rank testing
- Cox proportional hazards regression

Unlike binary classification, survival methods explicitly consider the timing of events and censored observations.

---

## Cross-Validation Strategy

To evaluate generalization performance, the classification models use five-fold cross-validation.

The dataset is divided into five predefined, outcome-stratified folds.

For each iteration:

1. Select four folds for training.
2. Reserve the remaining fold for validation.
3. Train a new model on the training observations.
4. Generate predictions for the held-out patients.
5. Repeat the process until each fold has served as the validation set.

At the end, each patient receives one out-of-fold prediction.

The original fold assignments are reused across feature sets to support consistent comparisons between models.

### Why This Matters

Evaluating a model on the same patients used to train it would provide an overly optimistic estimate of predictive performance.

Cross-validation reduces this problem by evaluating predictions on held-out observations.

However, internal cross-validation does not replace independent external validation.

---

## Model Evaluation

Because the dataset contains more living than deceased patients, overall accuracy alone is insufficient to evaluate performance.

The classification experiments consider:

| Metric | Purpose |
|---|---|
| Accuracy | Overall proportion of correct classifications |
| Precision | Proportion of predicted deaths that correspond to recorded deaths |
| Recall / Sensitivity | Proportion of recorded deaths correctly identified |
| Specificity | Proportion of living patients correctly identified |
| F1 Score | Harmonic mean of precision and recall |
| ROC-AUC | Discrimination across classification thresholds |

Classification metrics such as precision, recall, specificity, and F1 depend on the selected probability threshold.

ROC-AUC measures discrimination across thresholds.

---

## Research Results

### Random Forest Performance

The following ROC-AUC results were obtained from the original R Random Forest experiments.

| Feature Set | ROC-AUC |
|---|---:|
| Baseline | 0.663 |
| Early Treatment Response | 0.633 |
| Combined | **0.726** |

The combined model achieved the highest observed ROC-AUC among these Random Forest configurations.

Baseline characteristics alone performed better than early treatment response alone, while combining the two improved observed discrimination.

### Interpretation

These results suggest that baseline characteristics contain substantial predictive information.

Early treatment response also contributes information when considered alongside baseline characteristics, even though the early-response-only Random Forest model had lower observed ROC-AUC.

The models demonstrate moderate discrimination, but their performance is not sufficient to establish clinical usefulness.

Observed differences have not been established as statistically significant, and the models have not undergone independent external validation.

### Feature Importance

The Random Forest experiments also investigated permutation-based feature importance.

In the combined feature set, influential predictors included:

- Day 29 minimal residual disease (MRD)
- Cell origin
- Age

Permutation importance measures the change in model performance when a feature is disrupted. It should not be interpreted as evidence that a feature causally affects survival.

---

## Machine Learning Engineering

Following the original research project, the Random Forest component has been extended to improve reliability, maintainability, and reproducibility.

### Reusable Training Pipeline

The Random Forest training process was refactored into a reusable function:

`train_rf_cv()`

The function supports different feature sets and generates structured out-of-fold predictions for model evaluation.

This reduces duplicated training logic and makes experiments easier to reproduce.

### Data Validation

Validation checks are used to detect problems including:

- Duplicate patient identifiers
- Missing patient identifiers
- Invalid cross-validation folds
- Missing or invalid outcomes
- Invalid probability values
- Duplicate or incomplete prediction records

These checks help detect input and prediction integrity problems before reporting model results.

### Automated Unit and Integration Testing

The project includes automated tests using the R `testthat` package.

Tests cover:

- Evaluation metrics
- Prediction validation
- Cross-validation integrity
- Random Forest training behavior
- Integration of model training components

Integration testing uses small synthetic datasets to verify that model training and prediction generation work together.

### Reproducible Dependencies

The project uses `renv` for R dependency management.

The `renv.lock` file records the package environment so dependencies can be restored on another machine.

This improves reproducibility across development environments.

### Continuous Integration

GitHub Actions automatically runs the R testing workflow when code changes are pushed or submitted through supported pull requests.

The workflow:

1. Checks out the repository.
2. Configures the R environment on Ubuntu.
3. Installs required Linux system dependencies.
4. Restores R package dependencies through `renv`.
5. Checks dependency consistency.
6. Runs the automated test suite.

This allows implementation errors to be detected before changes are merged.

See the workflow configuration in:

`.github/workflows/r-tests.yml`

---

## Repository Layout

The repository separates data preparation, exploratory analysis, modeling, evaluation, and research documentation.

```text
leukemia-survival-dashboard/
│
├── .github/
│   └── workflows/             # GitHub Actions CI configuration
│
├── data/                      # Data acquisition documentation and cleaned data
│   └── README.md
│
├── scripts/                   # Cleaning, folds, imputation,
│                              # data dictionary, and shared feature sets
│
├── eda/                       # Exploratory data analysis
│
├── logistic/                  # Logistic and Lasso regression models
│
├── forest/                    # Random Forest models, training,
│                              # validation, and evaluation
│
├── survival/                  # Survival analysis
│
├── tests/
│   └── testthat/              # Automated R tests
│
├── results/
│   └── predictions/           # Model prediction outputs
│
├── report/                    # Final research report
│
├── slides/                    # Final research presentation
│
├── renv/                      # R dependency environment bootstrap
│
├── renv.lock                  # Locked R package dependencies
│
└── README.md                  # Project documentation
```

### Main Directories

- **`data/`** — Instructions for obtaining the raw data and understanding the cleaned files. See `data/README.md`.
- **`scripts/`** — Data cleaning, fold generation, imputation, data dictionary scripts, and shared feature definitions.
- **`eda/`** — Exploratory analysis of patient characteristics and outcomes.
- **`logistic/`** — Logistic regression and Lasso modeling.
- **`forest/`** — Random Forest training, feature importance, and evaluation.
- **`survival/`** — Kaplan–Meier and Cox survival analyses.
- **`report/`** — Final research report.
- **`slides/`** — Research presentation.
- **`tests/testthat/`** — R unit and integration tests.
- **`.github/workflows/`** — Automated testing configuration.

---

## Reproducing the Data

Detailed data acquisition and preparation instructions are available in:

**[data/README.md](data/README.md)**

This document explains how to obtain the source data and reconstruct the prepared datasets used in the original analysis.

The repository includes scripts for:

1. Cleaning the original clinical data.
2. Generating cross-validation fold assignments.
3. Preparing imputed data.
4. Creating a data dictionary.

Follow the instructions in `data/README.md` before attempting to reproduce the analyses.

---

## Getting Started

### Requirements

- R
- `renv`
- Access to the TARGET ALL clinical data

### 1. Clone the Repository

```bash
git clone https://github.com/JonBuwembo/leukemia-survival-dashboard.git
cd leukemia-survival-dashboard
```

### 2. Restore Dependencies

Open an R session in the repository directory and run:

```r
renv::restore()
renv::status()
```

This restores the package environment recorded in `renv.lock`.

### 3. Prepare the Dataset

Follow the procedures documented in:

`data/README.md`

### 4. Run Automated Tests

Run the following command from the project root in R:

```r
testthat::test_dir(
  "tests/testthat",
  reporter = "summary",
  stop_on_failure = TRUE
)
```

The automated R test suite is also executed through GitHub Actions.

### 5. Explore the Analyses

The modeling implementations are organized into separate folders:

- `logistic/`
- `forest/`
- `survival/`

Refer to the relevant analysis scripts and research report for experiment details.

---

## Project Limitations

### Class Imbalance

The modeling cohort contains substantially fewer deceased patients than living patients.

As a result, high accuracy can coexist with poor sensitivity for identifying recorded deaths.

### Complete-Case Selection Bias

The complete-case cohort excludes patients with missing predictor values.

Because excluded patients had different observed mortality proportions, complete-case filtering may introduce selection bias.

### Limited External Generalizability

Cross-validation evaluates performance within the available dataset.

The results have not been established on an independent external patient cohort.

### Timing of Predictors

Early treatment response measurements are collected after treatment begins.

They cannot be used to make predictions at the time of initial diagnosis.

### Survival Outcome Representation

Binary classification does not fully account for differences in follow-up duration and censoring.

Survival analysis provides a complementary approach to investigating time-to-event outcomes.

### Clinical Validation

The models have not been validated for clinical deployment.

Additional investigation would be required, including external validation, calibration assessment, uncertainty analysis, and evaluation of clinical applicability.

---

## Ongoing Development

The project is being extended beyond the original R research implementation.

### Python Machine Learning Pipeline

A Python implementation is under development using:

- pandas for data loading and validation
- scikit-learn for preprocessing and Random Forest training
- scikit-learn Pipeline and ColumnTransformer
- Five-fold cross-validation using the original fold assignments
- pytest for automated testing

The goal is to reproduce the experimental structure of the R models, compare results across implementations, and expand automated testing.

### Future Engineering Work

Potential additions include:

- MLflow experiment tracking
- Docker containerization
- FastAPI model-serving interface
- Interactive research dashboard
- Model monitoring and validation
- An AI-assisted interface for exploring research results

These are planned extensions rather than completed features.

---

## Contributors and Project History

### Original Research Team

This project was developed for **DS 5110 — Essentials in Data Science**, Fall 2026, at Northeastern University.

**Authors:**

- Jonathan Buwembo
- Priamos Koumas
- Shang-Yun Hsieh
- Uriel Olayinka
- Vivian Onyejiaka

The original team collaborated on data preparation, exploratory analysis, classification modeling, survival modeling, and research reporting.

### Subsequent Engineering Development

Following the original group project, Jonathan Buwembo continued developing the repository with a focus on:

- Modular Random Forest training
- Reusable cross-validation logic
- Data and prediction validation
- Automated unit and integration testing
- Reproducible dependency management
- GitHub Actions continuous integration
- Python machine learning implementation

The original research contributions remain attributed to the full team.

---

## Disclaimer

This repository is intended solely for educational research and software engineering demonstration.

It is not a clinically validated prediction system, medical device, or substitute for professional medical judgment.

Model predictions must not be used for patient diagnosis, treatment selection, or clinical decision-making.
