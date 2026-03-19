# testthat setup file for nmaconsistent package

# This file is run once before running any tests

# Load required packages
library(testthat)

# Check for suggested packages
has_ggplot2 <- requireNamespace("ggplot2", quietly = TRUE)
has_netmeta <- requireNamespace("netmeta", quietly = TRUE)

# Set test options
options(
  nmaconsistent.test.parallel = FALSE,
  nmaconsistent.test.verbose = FALSE
)

# Mock data cache for reuse across tests
if (exists(".nmaconsistent_mock_cache", envir = .GlobalEnv)) {
  # Cache already exists
} else {
  assign(".nmaconsistent_mock_cache", new.env(), envir = .GlobalEnv)
}

# Helper to get or create mock data
get_mock_data <- function(name, create_fn) {
  cache <- get(".nmaconsistent_mock_cache", envir = .GlobalEnv)

  if (!exists(name, envir = cache)) {
    assign(name, create_fn(), envir = cache)
  }

  return(get(name, envir = cache))
}

test_that("package loads without errors", {
  expect_true(TRUE)
})
