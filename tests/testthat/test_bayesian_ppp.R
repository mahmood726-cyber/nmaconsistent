# Test Bayesian Posterior Predictive Inconsistency Detection
# Tests for bayesian_ppp_inconsistency function and related utilities

test_that("bayesian_ppp_inconsistency returns correct structure", {
  skip_on_cran()

  mock_stanfit <- create_mock_stanfit()
  mock_data <- create_mock_network_data()

  result <- bayesian_ppp_inconsistency(mock_stanfit, mock_data, n_sim = 10)

  # Check class
  expect_s3_class(result, "bayesian_ppp_inconsistency")
  expect_s3_class(result, "inconsistency_result")

  # Check required elements
  expect_true(!is.null(result$ppp_values))
  expect_true(!is.null(result$flagged_comparisons))
  expect_true(!is.null(result$discrepancy_observed))
  expect_true(!is.null(result$model_info))
  expect_true(!is.null(result$call))
})

test_that("bayesian_ppp_inconsistency validates inputs", {
  skip_on_cran()

  mock_data <- create_mock_network_data()

  # Invalid model object
  expect_error(
    bayesian_ppp_inconsistency("not_a_model", mock_data),
    "'stan_model' must be a stanfit"
  )

  # Too few simulations
  mock_stanfit <- create_mock_stanfit()
  expect_warning(
    bayesian_ppp_inconsistency(mock_stanfit, mock_data, n_sim = 50),
    "'n_sim' < 100"
  )
})

test_that("bayesian_ppp_inconsistency handles different discrepancy types", {
  skip_on_cran()

  mock_stanfit <- create_mock_stanfit()
  mock_data <- create_mock_network_data()

  for (type in c("direct_indirect", "node_split", "design_by_treatment")) {
    result <- bayesian_ppp_inconsistency(
      mock_stanfit, mock_data,
      n_sim = 10,
      discrepancy_type = type
    )

    expect_s3_class(result, "bayesian_ppp_inconsistency")
    expect_equal(result$model_info$discrepancy_type, type)
  }
})

test_that("bayesian_ppp_inconsistency respects threshold parameter", {
  skip_on_cran()

  mock_stanfit <- create_mock_stanfit()
  mock_data <- create_mock_network_data()

  result <- bayesian_ppp_inconsistency(
    mock_stanfit, mock_data,
    n_sim = 10,
    threshold = 0.10
  )

  # Two-sided test: flagged if PPP < 0.10 or PPP > 0.90
  flagged <- result$flagged_comparisons
  ppp_vals <- result$ppp_values[flagged]

  if (length(flagged) > 0) {
    expect_true(all(ppp_vals < 0.10 | ppp_vals > 0.90))
  }
})

test_that("extract_posterior_samples handles different model types", {
  skip_on_cran()

  # Test stanfit
  mock_stanfit <- create_mock_stanfit()
  posterior <- extract_posterior_samples(mock_stanfit, 4, 2000, 1000)
  expect_true(is.data.frame(posterior))

  # Test nma_network (mock)
  mock_nma <- create_mock_nma_network()
  posterior <- extract_posterior_samples(mock_nma, 4, 2000, 1000)
  expect_true(is.data.frame(posterior) || is.null(posterior))
})

test_that("extract_treatments gets treatment names from data", {
  skip_on_cran()

  mock_data <- create_mock_network_data()

  treatments <- extract_treatments(mock_data, NULL)

  expect_true(is.character(treatments))
  expect_true(length(treatments) > 0)
})

test_that("get_comparisons_for_ppp returns valid comparisons", {
  skip_on_cran()

  mock_data <- create_mock_network_data()

  # All comparisons
  all_comps <- get_comparisons_for_ppp(mock_data, NULL)
  expect_true(length(all_comps) > 0)

  # Specific comparisons
  specific <- get_comparisons_for_ppp(mock_data, c("T1-T2", "T2-T3"))
  expect_true(length(specific) <= 2)
})

test_that("calculate_observed_discrepancy returns numeric values", {
  skip_on_cran()

  mock_data <- create_mock_network_data()

  for (type in c("direct_indirect", "node_split", "design_by_treatment")) {
    comparisons <- c("T1-T2", "T2-T3")
    disc <- calculate_observed_discrepancy(mock_data, comparisons, type)

    expect_true(is.numeric(disc))
    expect_true(length(disc) == length(comparisons))
  }
})

test_that("calculate_direct_indirect_discrepancy calculates correctly", {
  skip_on_cran()

  # Create data with both direct and indirect evidence
  data <- data.frame(
    treat1 = c("T1", "T2", "T1", "T3"),
    treat2 = c("T2", "T3", "T3", "T2"),
    TE = c(0.5, 0.3, 0.7, 0.2),
    seTE = c(0.1, 0.1, 0.12, 0.15)
  )

  disc <- calculate_direct_indirect_discrepancy(data, "T1", "T2")

  # Should return a numeric value
  expect_true(is.numeric(disc))
})

test_that("generate_predictive_data creates valid output", {
  skip_on_cran()

  original_data <- create_mock_network_data()
  posterior_sample <- list(
    d_T2 = 0.3,
    d_T3 = 0.5,
    sigma = 0.1
  )

  pred_data <- generate_predictive_data(posterior_sample, original_data)

  # Should have same structure as original
  expect_true(is.data.frame(pred_data))
  expect_true("TE" %in% names(pred_data))
  expect_true(nrow(pred_data) == nrow(original_data))
})

test_that("calculate_ppp_values returns valid probabilities", {
  skip_on_cran()

  obs_disc <- c(0.5, 0.3, 0.7)
  pred_disc <- matrix(rnorm(300), nrow = 100, ncol = 3)
  colnames(pred_disc) <- c("A-B", "B-C", "A-C")

  ppp <- calculate_ppp_values(obs_disc, pred_disc, colnames(pred_disc))

  # Should return values between 0 and 1
  expect_true(all(ppp >= 0 & ppp <= 1 | is.na(ppp)))
  expect_true(length(ppp) == length(obs_disc))
})

test_that("print.bayesian_ppp_inconsistency displays correctly", {
  skip_on_cran()

  mock_stanfit <- create_mock_stanfit()
  mock_data <- create_mock_network_data()

  result <- bayesian_ppp_inconsistency(mock_stanfit, mock_data, n_sim = 10)

  output <- capture.output(print(result))
  expect_true(any(grepl("Bayesian Posterior Predictive", output)))
  expect_true(any(grepl("Model Info", output)))
})

test_that("plot.bayesian_ppp_inconsistency creates valid ggplot", {
  skip_on_cran()
  skip_if_not_installed("ggplot2")

  mock_stanfit <- create_mock_stanfit()
  mock_data <- create_mock_network_data()

  result <- bayesian_ppp_inconsistency(mock_stanfit, mock_data, n_sim = 10)

  p <- plot(result)

  expect_s3_class(p, "ggplot")
})

# ============================================================================
# Helper Functions
# ============================================================================

#' Create Mock Stanfit Object
#' @keywords internal
create_mock_stanfit <- function() {

  # Create mock posterior samples
  n_samples <- 100
  n_treatments <- 4

  # Simulate treatment effects
  d <- matrix(rnorm(n_samples * (n_treatments - 1), 0, 0.3),
              nrow = n_samples)
  colnames(d) <- paste0("d_T", 2:n_treatments)

  # Sigma
  sigma <- rnorm(n_samples, 0.2, 0.05)

  posterior <- list(
    d = d,
    sigma = sigma
  )

  # Create mock stanfit object
  structure(
    list(
      simulator = function() NULL,
      sim = list(
        fnames_oi = c("d", "sigma"),
        pars_oi = c("d", "sigma"),
        dims = list(d = c(n_treatments - 1), sigma = 1),
        n_save = n_samples
      ),
      class = "stanfit",
      posterior = posterior
    )
  )
}

#' Create Mock Network Data
#' @keywords internal
create_mock_network_data <- function() {
  data.frame(
    studlab = paste0("Study_", 1:10),
    treat1 = rep(c("T1", "T2", "T3"), times = c(4, 3, 3)),
    treat2 = rep(c("T2", "T3", "T4"), times = c(4, 3, 3)),
    TE = rnorm(10, 0, 0.3),
    seTE = runif(10, 0.1, 0.2),
    event1 = rbinom(10, 100, 0.3),
    n1 = rep(100, 10),
    event2 = rbinom(10, 100, 0.25),
    n2 = rep(100, 10)
  )
}

#' Create Mock nma_network Object
#' @keywords internal
create_mock_nma_network <- function() {

  treatments <- c("T1", "T2", "T3", "T4")

  structure(
    list(
      treatments = treatments,
      n_treatments = length(treatments),
      reference = "T1"
    ),
    class = "nma_network"
  )
}
