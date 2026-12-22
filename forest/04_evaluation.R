# evaluate which model had stronger association with survival outcomes.

# PROCEDURE
# - utilized ranger, a package in R that provides fast implementation of 
#   Random Forest algorithms.
#
# - Utilized the 5-fold cross validation using previously assigned stratified folds
#   (approximately 80% of patients) were used for training, while, 
#   the remaining one fold (around 20%) was held out for validation.
#
# - Trained one Random Forest model per iteration and generated predicted
#   probabilities for patients in the held-out fold.
#
# - Repeated this procedure across all five folds for 
#   each feature set: baseline characteristics, early treatment response, 
#   and combined predictors.
#
# - Calculated ROC-AUC, accuracy, precision, recall (sensitivity), and specificity
#   to compare the performance of the three models.

# Results:
# At a classification threshold of 0.3, the combined random forest model 
# demonstrated stronger classification performance than the baseline and 
# early treatment response models, achieving an accuracy of 82.74%, precision
# of 44.79%, and a recall of 36.28%. 

# The early response model demonstrated
# less sensitivity than the baseline model (30.13% vs 35.56%), and accuracy, precision
# and specificity were higher. 

# This suggests that 
# survival-status classification may be improved by combining baseline and early treatment
# response variables. However, the combined model still failed to correctly identify
# 63% of deceased patients, showing its limitations in sensitivity.

# ASSIGNING WEIGHTS:
# - Dataset was imbalanced, containing 1,253 living patients and 239 deceased patients.
# - To address this imbalance, experimented with assigning greater weight to the minority class
# - The initial weights were living = 1 and Deceased = 5.24 based on the ratio of living and deceased
#   patients (1253/239)
# - class weights were used to influence how Random Forest evaluated potential splits, giving
#   greater focus on the minority class.
# - However, the weighted model demonstrated only minor changes in precision, accuracy, and specificity
#   compared with the unweighted model.
# - suggests class weighting provided limited improvement for the test model.

# Helper function to calculate model metrics.
evaluate_model <- function(actual, probabilities, threshold = 0.165) {
  
  # STEP 1: Convert probabilities into predicted classes
  predicted_status = ifelse(
    probabilities < threshold,
    "Living",
    "Deceased"
  )
  
  # STEP 2: Create the confusion matrix
  conf_matrix <- table(
    Actual = factor(actual, levels = c("Living", "Deceased")),
    Predicted = factor(predicted_status, levels = c("Living", "Deceased"))
  )
  
  # STEP 3: Extract TP, TN, FP, FN
  TP <- conf_matrix["Deceased", "Deceased"]
  TN <- conf_matrix["Living", "Living"]
  FP <- conf_matrix["Living", "Deceased"]
  FN <- conf_matrix["Deceased", "Living"]
  
  # STEP 4: Calculate classification metrics
  precision <- if (TP + FP == 0) {0} else {TP / (TP + FP)}
  recall <- if (TP + FN == 0) {0} else {TP / (TP + FN)}
  specificity <- if (TN + FP == 0) {0} else {TN / (TN + FP)}
  accuracy <- if (TP + FN +FP + TN == 0) {0} else ((TP + TN) / (TP + FN + FP + TN))
  
  # STEP 5: Calculate ROC-AUC
  roc_result = roc(
    response = actual,
    predictor = probabilities,
    levels = c("Living", "Deceased"),
    direction = "<"
  )
  
  f1 <- if (precision + recall == 0){0} else {2 * (precision * recall) / (precision + recall)}
  
  # STEP 6: Return all metrics in one row. [col names]
  return(data.frame(
    Accuracy = accuracy, 
    Precision = precision, 
    Recall = recall, 
    Specificity = specificity,
    F1_Score = f1,
    ROC_AUC = as.numeric(auc(roc_result))
  ))
}


# ROC curve baseline
roc_baseline <- roc(
  response = baseline_rf$predictions$actual,
  predictor = baseline_rf$predictions$probability,
  levels = c("Living", "Deceased"),
  direction = "<",
  quiet = TRUE
)

# ROC curve for early treatment response
roc_early <- roc(
  response = response_rf$predictions$actual,
  predictor = response_rf$predictions$probability,
  levels = c("Living", "Deceased"),
  direction = "<",
  quiet = TRUE
)

# ROC curve combined feature set
roc_combined <- roc(
  response = combined_rf$predictions$actual,
  predictor = combined_rf$predictions$probability,
  levels = c("Living", "Deceased"),
  direction = "<",
  quiet = TRUE
)




