
validate_folds <- function(data, n_folds = 5) {
  required <- c("patient_id", "fold", "deceased")
  
  if (!all(required %in% names(data))) {
    stop("Missing required columns")
  }
  
  if (anyNA(data$patient_id) || anyDuplicated(data$patient_id)) {
    stop("Patient IDS must be unique and non-missing")
  }
  
  if (anyNA(data$fold) || !all(data$fold %in% seq_len(n_folds))) {
    stop("Invalid fold assignments")
  }
  
  if (!setequal(unique(data$fold), seq_len(n_folds))) {
    stop("Not all cross validation folds are represented")
  }
  
  if (anyNA(data$deceased)) {
    stop("Missing outcome labels")
  }
  
  return(TRUE)
}