# combined from past two


source(here("scripts", "feature_sets.R"))

## PURPOSE 2: Determine whether early treatment response predicts survival better than baseline characteristics.

# Features:
# Bone Marrow Blasts Day 8
# Bone Marrow Blasts Day 29
# MRD Percentage Day 29 (Minimal Residual Disease)


source(here("scripts", "feature_sets.R"))

models <- list()
predictions <- list()
predicted_status <- list()
ground_truth_status <- list()
importance_scores <- list()


combined_formula <- reformulate(
  combined_vars,
  response = "deceased"
)

for (i in 1:5) {
  # extracts baseline_vars variable
  
  train_data = model_data |>
    filter(fold != i)
  
  val_data = model_data |>
    filter(fold == i)
  
  set.seed(5000 + i)
  
  rf_model <- ranger(
    combined_formula,
    data = train_data,
    num.trees = 500,
    mtry = 2,
    min.node.size = 5,
    importance = "permutation",
    probability = TRUE,
    class.weights = c(
      Living = 1,
      Deceased = 5.24 
    )
  )
  
  importance_scores[[i]] <- rf_model$variable.importance
  
  models[[i]] <- rf_model
  
  predictions[[i]] <- predict(
    rf_model,
    data = val_data
  )$predictions
  
  death_probabilities <- predictions[[i]][, "Deceased"]
  
  # process predictions
  predicted_status[[i]] <- ifelse(
    death_probabilities < 0.165,
    "Living",
    "Deceased"
  )
  
  # get the actual data
  ground_truth_status[[i]] <- val_data$deceased
}

print(table(train_data$deceased, useNA = "ifany"))

head(predicted_status)

# combine data from all 5 folds into two vectors
all_predicted <- unlist(predicted_status)
all_actual <- unlist(ground_truth_status)

conf_matrix <- table(
  Actual = all_actual,
  Predicted = all_predicted
)

print(conf_matrix)

# Deceased status is the positive class

# matrix[row, column] row = actual, col = prediction
TP <- conf_matrix["Deceased", "Deceased"]
TN <- conf_matrix["Living", "Living"]
FP <- conf_matrix["Living", "Deceased"]
FN <- conf_matrix["Deceased", "Living"]

# Specificity -> How well the model identifies actual negative cases
# Sensitivity/Recall -> How well the model identifies actual positive classes

accuracy <- (TP + TN) / (TP + TN + FP + FN)
precision <- TP / (TP + FP)
recall <- TP / (TP + FN)
specificity <- TN / (TN + FP)

library(pROC)

# return every row in deceased column
all_death_probabilities <- unlist(
  lapply(predictions, function(x) x[,"Deceased"])
)

# across 5 folds, return actual deceased status
all_actual <- as.character(unlist(ground_truth_status))

combined_results <- list(
  actual = all_actual,
  probabilities = all_death_probabilities
)

length(combined_results$actual)
length(combined_results$probabilities)

# importance of variables
importance_matrix <- do.call(rbind, importance_scores)

# average calculation of importance across every predictor
mean_importance <- colMeans(importance_matrix)


# Sort from highest to lowest importance
rank <- sort(mean_importance, decreasing = TRUE)

