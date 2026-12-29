library(ranger)
library(dplyr)
library(here)
library(readr)
library(pROC)
library(tidyverse)


patient_data <- readRDS(here("data", "clean", "patients_clean.rds"))

nrow(patient_data)

folds <- read_csv(here("data", "clean", "cv_folds.csv"))

# apply the folds to the model data.
model_data <- patient_data |>
  left_join(folds, by = "patient_id") |>
  filter(complete_case) |>
  mutate(
    deceased = factor(
      deceased,
      levels = c(0, 1),
      labels = c("Living", "Deceased")
    )
  )

nrow(model_data)

# Validation files sourced here.
source(here("forest", "validate_folds.R"))
source(here("forest", "validate_predictions.R"))

# load the feature sets
source(here("scripts", "feature_sets.R"))

# training function
source(here("forest", "train_rf_cv.R"))


baseline_rf <- train_rf_cv(
  model_data,
  baseline_vars
)

response_rf <- train_rf_cv(
  model_data,
  response_vars
)

combined_rf <- train_rf_cv(
  model_data,
  combined_vars
)

stopifnot(
  setequal(
    baseline_rf$predictions$patient_id,
    combined_rf$predictions$patient_id
  ),
  setequal(
    response_rf$predictions$patient_id,
    combined_rf$predictions$patient_id
  )
)

nrow(baseline_rf$predictions)
nrow(response_rf$predictions)
nrow(combined_rf$predictions)

# Evaluation function
source(here("forest", "04_evaluation.R"))

baseline_metrics <- evaluate_model(
  actual = baseline_rf$predictions$actual,
  probabilities = baseline_rf$predictions$score,
  threshold = 0.165
)

early_metrics <- evaluate_model(
  actual = response_rf$predictions$actual,
  probabilities = response_rf$predictions$score,
  threshold = 0.165
)

combined_metrics <- evaluate_model(
  actual = combined_rf$predictions$actual,
  probabilities = combined_rf$predictions$score,
  threshold = 0.165
)


# ROC curve baseline
roc_baseline <- roc(
  response = baseline_rf$predictions$actual,
  predictor = baseline_rf$predictions$score,
  levels = c("Living", "Deceased"),
  direction = "<",
  quiet = TRUE
)

# ROC curve for early treatment response
roc_early <- roc(
  response = response_rf$predictions$actual,
  predictor = response_rf$predictions$score,
  levels = c("Living", "Deceased"),
  direction = "<",
  quiet = TRUE
)

# ROC curve combined feature set
roc_combined <- roc(
  response = combined_rf$predictions$actual,
  predictor = combined_rf$predictions$score,
  levels = c("Living", "Deceased"),
  direction = "<",
  quiet = TRUE
)


# Check if every single patient has a prediction
preds <- combined_rf$predictions
stopifnot(
  nrow(preds) == nrow(model_data),
  !anyDuplicated(preds$patient_id),
  !anyNA(preds$score),
  all(preds$score >= 0 & preds$score <= 1),
  setequal(preds$patient_id, model_data$patient_id)
)

# print(table(preds$fold))

# ROC Curves
plot(
  roc_baseline,
  col = "blue",
  lwd = 2,
  main = "Random Forest ROC Curve Comparison",
  legacy.axes = TRUE
)

lines(roc_early, col = "red", lwd = 2, add = TRUE)
lines(roc_combined, col = "darkgreen", lwd = 2, add = TRUE)

abline(a = 0, b = 1, lty = 2, col = "grey")

legend(
  "bottomright",
  legend = c(
    paste0("Baseline (AUC = ", round(auc(roc_baseline), 3), ")"),
    paste0("Early Response (AUC = ", round(auc(roc_early), 3), ")"),
    paste0("Combined (AUC = ", round(auc(roc_combined), 3), ")")
  ),
  col = c("blue", "red", "darkgreen"),
  lwd = 2,
  bty = "n"
)

# Metrics summary, [row names]
final_table <- dplyr::bind_rows(
  Baseline = baseline_metrics,
  Early_Response = early_metrics,
  Combined = combined_metrics,
  .id = "Model"
)

print("Final Table:")
print(final_table)


# Variable importance ranking
print(rank)
# 
# importance_df <- data.frame(
#   Predictor = names(mean_importance),
#   Importance = as.numeric(mean_importance)
# )
# 
# ggplot(
#   importance_df,
#   aes(x = reorder(Predictor, Importance), y = Importance)
# ) + 
#   geom_col(fill = "steelblue") +
#   coord_flip() +
#   labs(
#     title = "Combined Random Forest Importance",
#     x = "Predictor",
#     y = "Importance",
#   ) + 
#   theme_minimal()
source(here("scripts", "save_predictions.R"))

# validate predictions again using team code.
save_rf <- function(results, feature_set) {
  predictions <- data.frame(
    patient_id = results$patient_id,
    fold = results$fold,
    score = results$score
  )
  
  save_predictions(
    predictions,
    model = "rf",
    feature_set = feature_set,
    data_version = "complete_case"
  )
}

save_rf(baseline_rf$predictions, feature_set = "baseline")
save_rf(response_rf$predictions, feature_set = "response")
save_rf(combined_rf$predictions, feature_set = "combined")

