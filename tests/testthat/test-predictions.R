library(testthat)
library(here)
source(here::here("forest", "validate_predictions.R"))

test_that("Prediction validator accepts valid predictions", {
  
  patients <- data.frame(
    patient_id = c("P1", "P2", "P3"),
    fold = c(1, 2, 3)
  )
  
  predictions <- data.frame(
    patient_id = c("P1", "P2", "P3"),
    fold = c(1, 2, 3),
    score = c(0.9, 0.41, 0.63)
  )
  
  expect_true(
    validate_predictions(predictions, patients)
  )
})


test_that("Prediction validator rejects invalid probabilities", {
  patients <- data.frame(
    patient_id = c("P1", "P2", "P3", "P4"),
    fold = c(1, 2, 3, 4)
  )
  
  predictions <- data.frame(
    patient_id = c("P1", "P2", "P3", "P4"),
    fold = c(1, 2, 3, 4),
    score = c(0.13, 0.25, 1.65, 0.97)
  )
  
  expect_error(
    validate_predictions(predictions, patients),
    "Prediction probabilities must be between 0 and 1"
  )
})


test_that("Duplicate patient Ids in expected patients are rejected", {
  patients <- data.frame(
    patient_id = c("P1", "P2", "P2", "P4"),
    fold = c(1, 2, 3, 4)
  )
  
  predictions <- data.frame(
    patient_id = c("P1", "P2", "P3", "P4"),
    fold = c(1, 2, 3, 4),
    score = c(0.13, 0.25, 0.65, 0.97)
  )
  
  expect_error(
    validate_predictions(predictions, patients),
    "Duplicate IDs detected in expected patients"
  )
})


test_that("Duplicate patient Ids in prediction patients are rejected", {
  patients <- data.frame(
    patient_id = c("P1", "P2", "P3", "P4"),
    fold = c(1, 2, 3, 4)
  )
  
  predictions <- data.frame(
    patient_id = c("P1", "P2", "P4", "P4"),
    fold = c(1, 2, 3, 4),
    score = c(0.13, 0.25, 0.65, 0.97)
  )
  
  expect_error(
    validate_predictions(predictions, patients),
    "Duplicate patient IDs in prediction detected"
  )
})


test_that("Patient validator rejects missing patient ids", {
  patients <- data.frame(
    patient_id = c("P1", "P2", "P3", "P4"),
    fold = c(1, 2, 3, 4)
  )
  
  predictions <- data.frame(
    patient_id = c("P1", "P2", NA, "P4"),
    fold = c(1, 2, 3, 4),
    score = c(0.13, 0.25, 0.65, 0.97)
  )
  
  expect_error(
    validate_predictions(predictions, patients),
    "Missing patient IDs"
  )
})


test_that("Patient validator rejects IDs that do not match across actual
          and predicted patients", {
            patients <- data.frame(
              patient_id = c("P1", "P2", "P3", "P4", "P5"),
              fold = c(1, 2, 3, 4, 5)
            )
            
            predictions <- data.frame(
              patient_id = c("P1", "P2", "P6", "P4", "P3"),
              fold = c(1, 2, 3, 4, 5),
              score = c(0.13, 0.25, 0.65, 0.97, 0.41)
            )
            
            expect_error(
              validate_predictions(predictions, patients),
              "Patient IDs do not match across actual and predicted patients"
            )
          })


test_that("Patient validator rejects mismatching fold assignments", {
            patients <- data.frame(
              patient_id = c("P1", "P2", "P3", "P4", "P5"),
              fold = c(1, 2, 3, 4, 5)
            )
            
            predictions <- data.frame(
              patient_id = c("P1", "P2", "P5", "P4", "P3"),
              fold = c(1, 2, 3, 4, 5),
              score = c(0.13, 0.25, 0.65, 0.97, 0.41)
            )
            
            expect_error(
              validate_predictions(predictions, patients),
              "Prediction fold assignment do not match"
            )
          })


test_that("Patient validator rejects invalid cross-validation folds", {
  patients <- data.frame(
    patient_id = c("P1", "P2", "P3", "P4", "P5", "P6"),
    fold = c(1, 2, 3, 4, 5, 5)
  )
  
  predictions <- data.frame(
    patient_id = c("P1", "P2", "P3", "P4", "P5", "P6"),
    fold = c(1, 2, 3, 4, 5, 6),
    score = c(0.13, 0.25, 0.65, 0.97, 0.88, 0.23)
  )
  
  expect_error(
    validate_predictions(predictions, patients),
    "Invalid cross-validation folds"
  )
})