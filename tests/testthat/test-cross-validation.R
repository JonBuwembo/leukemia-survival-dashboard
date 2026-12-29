library(testthat)
library(here)

source(here("forest", "validate_folds.R"))

test_that("valid cross-validation folds pass", {
  
  data <- data.frame(
    patient_id = paste0("P", 1:10),
    fold = rep(1:5, each = 2),
    deceased = rep(c("Living", "Deceased"), 5)
  )
  
  expect_true(validate_folds(data))
})


test_that("duplicate patients are rejected", {
  
  data <- data.frame(
    patient_id = c("P1", "P1", paste0("P", 3:10)),
    fold = rep(1:5, each = 2),
    deceased = rep(c("Living", "Deceased"), 5)
  )
  
  expect_error(
    validate_folds(data),
    "Patient IDS must be unique"
    )
})


test_that("Invalid fold numbers are rejected", {
  
  data <- data.frame(
    patient_id = paste0("P", 1:10),
    fold = c(6, rep(1:5, length.out = 9)),
    deceased = rep(c("Living", "Deceased"), 5)
  )
  
  expect_error(
    validate_folds(data),
    "Invalid fold assignments"
  )
})


test_that("Missing required columns", {
  data <- data.frame(
    patient_id = paste0("P", 1:10),
    deceased = rep(c("Living", "Deceased"), 5)
  )
  
  expect_error(
    validate_folds(data),
    "Missing required columns"
  )
})

test_that("Missing outcome labels", {
  data <- data.frame(
    patient_id = paste0("P", 1:10),
    fold = c(rep(1:5, each = 2)),
    deceased = rep(c("Living", NA), 5)
  )
  
  expect_error(
    validate_folds(data),
    "Missing outcome labels"
  )
})


test_that("Training and Testing sets are disjoint", {
  data <- data.frame(
    patient_id = paste0("P", 1:10),
    fold = rep(1:5, each = 2)
  )
  
  for (k in 1:5) {
    
    # examining rows in data frame
    train <- data[data$fold != k, ]
    validation <- data[data$fold == k, ]
    
    expect_length(
      intersect(
        train$patient_id,
        validation$patient_id
      ), 
      0
    )
  }
})



