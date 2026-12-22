
validate_predictions <- function(predictions, expected_patients) {
  
  required_cols <- c("patient_id", "fold", "score")
  
  if(!all(required_cols %in% names(predictions))){
    stop("Missing required prediction columns")
  }
  
  if(anyNA(predictions$patient_id)){
    stop("Missing patient IDs")
  }
  
  if(anyDuplicated(predictions$patient_id)) {
    stop("Duplicate patient IDs in prediction detected")
  }
  
  if(anyNA(predictions$score)) {
    stop("Missing patient probability scores detected")
  }
  
  if(!is.numeric(predictions$score) || !any(is.finite(predictions$score))) {
    stop("Prediction scores must be finite numbers")
  }
  
  if(any(predictions$score < 0 | predictions$score > 1)) {
    stop("Prediction probabilities must be between 0 and 1")
  }
  
  if(anyNA(predictions$fold) || !all(predictions$fold %in% 1:5)) {
    stop("Invalid cross-validation folds")
  }
  
  if(anyDuplicated(expected_patients$patient_id)) {
    stop("Duplicate IDs detected in expected patients")
  }
    
  if(!setequal(predictions$patient_id, expected_patients$patient_id)) {
    stop("Patient IDs do not match across actual and predicted patients")
  }
  
  # match() returns positions
  # patient$fold[pos] = fold at that position.
  expected_folds <- expected_patients$fold[
    match(predictions$patient_id, expected_patients$patient_id)]
  
  if(!identical(
    as.integer(predictions$fold), 
    as.integer(expected_folds)
  )) {
    stop("Prediction fold assignment do not match")
  }
  
  return(TRUE)
}