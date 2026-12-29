library(testthat)
library(here)

source(here("forest", "04_evaluation.R"))

# RUN testthat::test_file("tests/testthat/test-evaluation.R") from project root

# We know correct results, 5 Tests

test_that("Evaluation metrics are correctly calculated", {
  
  actual <- c(
    "Deceased", "Deceased", "Living", "Living"
  )
  
  probabilites <- c(
    0.9, 0.2, 0.7, 0.1
  )
  
  result <- evaluate_model(
    actual,
    probabilites,
    threshold = 0.5
  )
  
  
  expect_equal(result$Accuracy, 0.5)
  expect_equal(result$Precision, 0.5)
  expect_equal(result$Recall, 0.5)
  expect_equal(result$Specificity, 0.5)
  expect_equal(result$F1_Score, 0.5)
})


test_that("evaluation handles unequal precision and recall", {
  
  actual <- c(
    "Deceased", "Deceased", "Deceased",
    "Living", "Living", "Living", "Living"
  )
  
  probabilities <- c(
    0.9, 0.8, 0.2, 
    0.7, 0.1, 0.1, 0.1
  )
  
  result <- evaluate_model(
    actual,
    probabilities,
    threshold = 0.5
  )
  
  expect_equal(result$Accuracy, 5 / 7)
  expect_equal(result$Precision, 2 / 3)
  expect_equal(result$Recall, 2 / 3)
  expect_equal(result$Specificity, 3 / 4)
  expect_equal(result$F1_Score, 2 / 3)
})

test_that("Perfect predictions", {
  actual <- c(
    "Deceased", "Deceased",
    "Living", "Living"
  )
  
  probabilities <- c(
    0.9, 0.8,
    0.4, 0.2
  )
  
  result <- evaluate_model(
    actual,
    probabilities,
    threshold = 0.5
  )
  
  expect_equal(result$Accuracy, 1)
  expect_equal(result$Precision, 1)
  expect_equal(result$Recall, 1)
  expect_equal(result$Specificity, 1)
  expect_equal(result$F1_Score, 1)
})

test_that("Probabilities equal to threshold predict Deceased", {
  
  actual <- c(
    "Deceased", "Living",
    "Living", "Deceased"
  )
  
  probabilities <- c(
    0.5, 0.49,
    0.2, 0.7
  )
  
  result <- evaluate_model(
    actual,
    probabilities,
    threshold = 0.5
  )
  
  expect_equal(result$Accuracy, 1)
  expect_equal(result$Precision, 1)
  expect_equal(result$Recall, 1)
  expect_equal(result$Specificity, 1)
  expect_equal(result$F1_Score, 1)
})

test_that("No positive predictions", {
  
  actual <- c(
    "Living", "Living",
    "Deceased", "Deceased"
  )
  
  probabilities <- c(
    0.1, 0.2, 0.3, 0.4
  )
  
  result <- evaluate_model(
    actual,
    probabilities,
    threshold = 0.5
  )
  
  expect_equal(result$Recall, 0)
  expect_equal(result$Specificity, 1)
  expect_equal(result$Accuracy, 0.5)
  
  expect_equal(result$Precision, 0)
  expect_equal(result$F1_Score, 0)
})



