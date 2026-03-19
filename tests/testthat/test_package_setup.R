# Testing Infrastructure for nmaconsistent
# This file sets up the testing environment

# Set random seed for reproducibility
set.seed(12345)

# Test configuration
test_that("Package loads without errors", {
  expect_true(requireNamespace("nmaconsistent", quietly = TRUE))
})

test_that("All exported functions are available", {
  # Load the package to make functions available
  library(nmaconsistent)

  # Check that main functions exist
  expect_true(exists("kl_inconsistency", mode = "function"))
  expect_true(exists("local_global_hybrid", mode = "function"))
  expect_true(exists("bootstrap_inconsistency", mode = "function"))
  expect_true(exists("contrast_inconsistency", mode = "function"))
  expect_true(exists("compare_all_methods", mode = "function"))
  expect_true(exists("recommend_method", mode = "function"))
})
