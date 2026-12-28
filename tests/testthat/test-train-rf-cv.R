library(testthat)
library(here)

source(here("forest", "validate_folds.R"))
source(here("forest", "validate_predictions.R"))
source(here("forest", "train_rf_cv.R"))

test_that("Random Forest CV pipeline works, pipeline integration test", {
  
  set.seed(5110)
  
  # Synthetic dataset: 100 patients
  n <- 100
  
  data <- data.frame(
    patient_id = paste0("P",seq_len(n)),
    fold = rep(1:5, each = 20),
    age = runif(n, 1, 18),
    wbc = runif(n, 5, 100),
    deceased = factor(
      rep(c("Living", "Deceased"), each = 10, times = 5),
      levels = c("Living", "Deceased")
    )
  )
  
  results <- train_rf_cv(
    data = data,
    features = c("age", "wbc"),
    num_trees = 20,
    mtry = 1
  )
  
  # validation
  expect_equal(length(results$predictions$score), n)
  
  expect_setequal(
    results$predictions$patient_id, 
    data$patient_id
  )
  
  expect_true(
    all(results$predictions$score >= 0 & 
        results$predictions$score <= 1)
  )
  
  expect_true(
    all(!is.na(results$predictions$score))
  )
  
  expect_setequal(
    names(results$importance),
    c("age", "wbc")
  )
})