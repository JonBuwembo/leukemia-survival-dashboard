library(dplyr)
library(ranger)

train_rf_cv <- function(data, features, 
                        num_trees = 500, mtry = NULL, 
                        min_node_size = 5, 
                        class_weight = NULL) {
  
  # number of predictors in each decision tree reproducible
  if (is.null(mtry)) {
    mtry <- max(1, floor(sqrt(length(features))))
  }
  
  formula <- reformulate(features, response = "deceased")
  
  prediction_list <- vector("list", 5)
  importance_list <- vector("list", 5)
  
  # validate folds before training
  validate_folds(data, 5)
  
  for (k in 1:5) {
    
    train <- filter(data, fold != k)
    validation <- filter(data, fold == k)
    
    set.seed(5000 + k)
    
    model <- ranger(
      formula = formula,
      data = train,
      probability = TRUE,
      num.trees = num_trees,
      mtry = mtry,
      min.node.size = min_node_size,
      class.weights = class_weight,
      importance = "permutation"
    )
    
    probabilities <- predict(
      model,
      data = validation
    )$predictions[, "Deceased"]
    
    # data frame of prediction results
    # 5 folds, one data frame per fold
    prediction_list[[k]] <- data.frame(
      patient_id = validation$patient_id,
      fold = validation$fold,
      actual = as.character(validation$deceased),
      score = probabilities
    )
    
    # importance list for this fold
    importance_list[[k]] <- model$variable.importance
  }
  
  # combining all held out predictions
  all_predictions <- bind_rows(prediction_list)
  
  # Validation before returning
  expected_patients <- data |>
    select(patient_id, fold)
  
  validate_predictions(all_predictions, expected_patients)
  
  # bind predictions into one big data frame
  return(list(
    predictions = bind_rows(prediction_list),
    importance = colMeans(do.call(rbind, importance_list))
  ))
  
}