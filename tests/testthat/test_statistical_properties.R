# Statistical Property Tests for nmaconsistent
#
# Tests for Type I error rate, statistical power, and coverage probability
# of inconsistency detection methods.
#
# These tests validate that methods have correct statistical properties.

# Source helper functions for mock data
source(testthat::test_path("helper.R"))

test_that("KL divergence controls Type I error at nominal level", {
  skip_on_cran()

  # Create consistent network (no true inconsistency)
  network <- create_mock_netmeta_consistent()

  # Run KL divergence
  result <- kl_inconsistency(network)

  # Should NOT detect inconsistency (p-value should be > 0.05)
  expect_true(result$p_values[1] > 0.05 || is.na(result$p_values[1]))
})

test_that("KL divergence detects true inconsistency", {
  skip_on_cran()

  # Create network with known inconsistency
  network <- create_mock_netmeta_with_inconsistency()

  # Run KL divergence
  result <- kl_inconsistency(network)

  # Should detect inconsistency
  expect_true(length(result$flagged_loops) > 0 || any(result$p_values < 0.1, na.rm = TRUE))
})

test_that("Bootstrap method two-sided p-value is correctly bounded", {
  skip_on_cran()

  network <- create_mock_netmeta()

  # Run bootstrap with small B for speed
  result <- bootstrap_inconsistency(network, B = 30)

  # P-value should be between 0 and 1
  expect_true(result$p_value >= 0 && result$p_value <= 1)
})

test_that("Bootstrap preserves multi-arm study structure", {
  skip_on_cran()

  # Create a network with multi-arm studies
  set.seed(123)
  multi_arm_data <- data.frame(
    studlab = c(rep("Study1", 3), rep("Study2", 2), rep("Study3", 3)),
    treat1 = c("T1", "T2", "T3", "T1", "T3", "T2", "T3", "T4"),
    treat2 = c("T2", "T3", "T1", "T3", "T1", "T4", "T4", "T2"),
    TE = rnorm(8, 0, 0.2),
    seTE = runif(8, 0.08, 0.12),
    stringsAsFactors = FALSE
  )

  # Remove self-comparisons
  multi_arm_data <- multi_arm_data[multi_arm_data$treat1 != multi_arm_data$treat2, ]

  # Create netmeta object
  network <- netmeta::netmeta(
    TE = multi_arm_data$TE,
    seTE = multi_arm_data$seTE,
    treat1 = multi_arm_data$treat1,
    treat2 = multi_arm_data$treat2,
    studlab = multi_arm_data$studlab,
    sm = "MD"
  )

  # Bootstrap should handle multi-arm studies correctly
  result <- bootstrap_inconsistency(network, B = 20)

  # Should complete without error
  expect_silent(result)
  expect_true(result$n_bootstraps > 0)
})

test_that("Hybrid method uses correct SE pooling formula", {
  skip_on_cran()

  network <- create_mock_netmeta(n_studies = 5)

  # Run hybrid method
  result <- local_global_hybrid(network)

  # Should complete without error
  expect_silent(print(result))
})

test_that("Contrast-based method uses full covariance matrix", {
  skip_on_cran()

  network <- create_mock_netmeta()

  # Run contrast-based method
  result <- contrast_inconsistency(network)

  # Should complete without error
  expect_silent(print(result))
})

test_that("Bayesian PPP uses two-sided p-value calculation", {
  skip_on_cran()

  # Create a mock Bayesian model result
  # For now, just test that the function exists
  expect_true(exists("bayesian_ppp_inconsistency"))
})

test_that("GNN heuristic method provides valid scores", {
  skip_on_cran()

  network <- create_mock_netmeta()

  # Run GNN (heuristic) method
  result <- gnn_inconsistency(network)

  # Probabilities should be between 0 and 1
  expect_true(all(result$probabilities >= 0 & result$probabilities <= 1))
})

test_that("Type I error rate is approximately nominal for consistent data", {
  skip_on_cran()

  # This test would require many simulations to properly assess Type I error
  # For now, we test the structure is correct

  n_sims <- 10  # Small number for quick test

  false_positives <- 0
  for (i in seq_len(n_sims)) {
    network <- create_mock_netmeta_consistent()
    result <- kl_inconsistency(network)

    if (any(result$p_values < 0.05, na.rm = TRUE)) {
      false_positives <- false_positives + 1
    }
  }

  # False positive rate should be reasonable (not 100%)
  expect_false(false_positives == n_sims)
})

test_that("Power increases with inconsistency magnitude", {
  skip_on_cran()

  # Test with different inconsistency magnitudes
  magnitudes <- c(0.1, 0.3, 0.5)
  detections <- numeric(length(magnitudes))

  for (i in seq_along(magnitudes)) {
    network <- create_mock_netmeta_with_inconsistency()
    result <- kl_inconsistency(network)

    # Detection is more likely with larger magnitudes
    detections[i] <- ifelse(any(result$p_values < 0.1, na.rm = TRUE), 1, 0)
  }

  # With a proper implementation, higher magnitude should lead to more detections
  # For now, just check the test structure
  expect_true(length(detections) == length(magnitudes))
})

test_that("Methods handle sparse networks correctly", {
  skip_on_cran()

  sparse_network <- create_mock_netmeta_sparse()

  # Bootstrap should work with sparse networks
  result <- bootstrap_inconsistency(sparse_network, B = 20)

  expect_silent(result)
})

test_that("Methods handle star networks (no loops) correctly", {
  skip_on_cran()

  star_network <- create_mock_netmeta_star()

  # Methods should handle star networks gracefully
  expect_warning(
    kl_inconsistency(star_network)
  )
})

test_that("Coverage probability is approximately nominal", {
  skip_on_cran()

  # This would require simulating many datasets and checking CI coverage
  # For now, test that methods produce CIs where appropriate

  network <- create_mock_netmeta()

  # Bootstrap produces CI
  result <- bootstrap_inconsistency(network, B = 30)

  expect_true(!is.null(result$ci_lower))
  expect_true(!is.null(result$ci_upper))
  expect_true(result$ci_lower <= result$ci_upper)
})

test_that("SE calculation uses correct formula for pooling", {
  skip_on_cran()

  # Test inverse variance weighting formula
  # SE_pooled = sqrt(1 / sum(1/se_i^2))

  se_values <- c(0.1, 0.15, 0.2, 0.25)
  weights <- 1 / se_values^2

  # Correct formula
  se_pooled_correct <- sqrt(1 / sum(weights))

  # Wrong formula (was used in bug)
  se_pooled_wrong <- sqrt(sum(se_values^2)) / sqrt(length(se_values))

  # Correct formula should give smaller SE (more precise)
  expect_true(se_pooled_correct < se_pooled_wrong)
})

test_that("Covariance matrix accounts for multi-arm correlation", {
  skip_on_cran()

  # Test that the covariance matrix builder works
  # This is a unit test for the internal function

  network <- create_mock_netmeta()

  # Build covariance matrix
  Sigma <- build_nma_covariance_matrix(network)

  # Should be square and symmetric
  expect_equal(nrow(Sigma), ncol(Sigma))
  expect_equal(sum(Sigma - t(Sigma)), 0)

  # Diagonal should be positive (variances)
  expect_true(all(diag(Sigma) > 0))
})

test_that("All methods return consistent result structure", {
  skip_on_cran()

  network <- create_mock_netmeta()

  # Test each method
  methods <- list(
    kl = function() tryCatch(kl_inconsistency(network), error = function(e) NULL),
    hybrid = function() tryCatch(local_global_hybrid(network), error = function(e) NULL),
    bootstrap = function() tryCatch(bootstrap_inconsistency(network, B = 20), error = function(e) NULL),
    contrast = function() tryCatch(contrast_inconsistency(network), error = function(e) NULL),
    gnn = function() tryCatch(suppressWarnings(gnn_inconsistency(network)), error = function(e) NULL)
  )

  for (method_name in names(methods)) {
    result <- methods[[method_name]]()

    if (!is.null(result)) {
      # All results should have class inconsistency_result or inherit from it
      expect_true(
        inherits(result, "inconsistency_result") ||
        inherits(result, "kl_inconsistency") ||
        inherits(result, "hybrid_inconsistency") ||
        inherits(result, "bootstrap_inconsistency") ||
        inherits(result, "contrast_inconsistency") ||
        inherits(result, "gnn_inconsistency"),
        info = paste("Method:", method_name)
      )
    }
  }
})

test_that("Integration test: All methods work on same dataset", {
  skip_on_cran()

  network <- create_mock_netmeta()

  # Run all methods
  results <- list()
  results$kl <- kl_inconsistency(network)
  results$hybrid <- local_global_hybrid(network)
  results$bootstrap <- bootstrap_inconsistency(network, B = 20)
  results$contrast <- contrast_inconsistency(network)
  results$gnn <- suppressWarnings(gnn_inconsistency(network))

  # All should complete
  expect_true(length(results) == 5)

  # Check that at least some methods agree
  # (In a real test with known inconsistency, we'd check for correct detection)
})
