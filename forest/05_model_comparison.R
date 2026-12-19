library(dplyr)
library(readr)
library(here)
library(pROC)

# Original dataset
patients <- readRDS(
  here("data", "clean", "patients_clean.rds")
)

# fold assignments
folds <- read_csv(
  here("data", "clean", "cv_folds.csv"),
  show_col_types = FALSE
)

# With folds
actual_data <- patients |>
  filter(complete_case) |>
  select(patient_id, deceased) |>
  left_join(folds, by = "patient_id")

# evaluate saved predictions
evaluate_saved <- function(predictions,
                           actual_data,
                           threshold = 0.165) {
  
  #validation, matching prediction rows
  stopifnot(
    !anyDuplicated(predictions$patient_id),
    !anyNA(predictions$patient_id),
    setequal(predictions$patient_id, actual_data$patient_id)
  )
  
  data <- predictions |>
    inner_join(
      actual_data,
      by = "patient_id",
      suffix = c("", "_actual") 
    )
  
  # second validation check
  stopifnot(
    nrow(data) == nrow(actual_data),
    all(data$fold == data$fold_actual),
    !anyNA(data$score),
    all(data$score >= 0 & data$score <= 1)
  )
  
  # 0 = living, 1 = Deceased
  actual <- data$deceased
  probabilities <- data$score
  
  predicted <- as.integer(
    probabilities >= threshold
  )
  
  TP <- sum(actual == 1 & predicted == 1)
  TN <- sum(actual == 0 & predicted == 0)
  FP <- sum(actual == 0 & predicted == 1)
  FN <- sum(actual == 1 & predicted == 0)
  
  precision <- if (TP + FP == 0) 0 else TP / (TP + FP)
  recall <- TP / (TP + FN)
  specificity <- TN / (TN + FP)
  accuracy <- (TP + TN) / length(actual)
  
  f1 <- if (precision + recall == 0) {
    0
  } else {
    2 * precision * recall / (precision + recall)
  }
  
  roc_obj <- pROC::roc(
    response = actual,
    predictor = probabilities,
    levels = c(0, 1),
    directions = "<",
    quiet = TRUE
  )
  
  data.frame(
    Accuracy = accuracy,
    Precision = precision,
    Recall = recall,
    Specificity = specificity,
    F1 = f1,
    ROC_AUC = as.numeric(pROC::auc(roc_obj)),
    Brier = mean((probabilities - actual)^2)
  )
}


# loop through all models and feature sets

models <- c("logistic", "lasso", "rf")
feature_sets <- c("baseline", "response", "combined")

comparison_list <- list()

for (model in  models) {
  for (feature in feature_sets) {
     file_name <- paste0(model,"_", feature, "_complete_case.csv")
     
     path <- here("results", "predictions", file_name)
     
     predictions <- read_csv(path, show_col_types = FALSE)
     
     metrics <- evaluate_saved(predictions, actual_data)
     
     metrics$Model <- model
     metrics$Feature_set <- feature
     
     comparison_list[[paste(model, feature)]] <- metrics
     
  }
}


# combine all data frames into one table
comparison_table <- bind_rows(comparison_list)

print(comparison_table)

library(ggplot2)

graphics.off()

ggplot(comparison_table, 
       aes(
         x = Feature_set, 
         y = ROC_AUC,
         fill = Model
         )
       ) + 
  geom_col(
    position = position_dodge(width = 0.8),
    width = 0.7
  ) + 
  coord_cartesian(ylim = c(0,1)) +
  labs(
    title = "ROC_AUC Comparison Across Models",
    x = "Feature Set",
    y = "ROC-AUC",
    fill = "Algorithm"
  ) +
  theme_minimal()
  
  
  
