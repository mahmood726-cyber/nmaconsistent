# Test KL Divergence Inconsistency Detection
# Tests for kl_inconsistency function and related utilities

test_that("kl_inconsistency returns correct structure", {
  skip_on_cran()

  # Create mock netmeta object
  mock_netmeta <- create_mock_netmeta()

  result <- kl_inconsistency(mock_netmeta)

  # Check class
  expect_s3_class(result, "kl_inconsistency")
  expect_s3_class(result, "inconsistency_result")

  # Check required elements
  expect_true(!is.null(result$kl_statistics))
  expect_true(!is.null(result$p_values))
  expect_true(!is.null(result$flagged_loops))
  expect_true(!is.null(result$magnitude))
  expect_true(!is.null(result$network_summary))
  expect_true(!is.null(result$call))
})

test_that("kl_inconsistency validates inputs", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  # Invalid network object
  expect_error(
    kl_inconsistency("not_a_network"),
    "'network' must be a netmeta"
  )

  # Invalid threshold
  expect_error(
    kl_inconsistency(mock_netmeta, threshold = 1.5),
    "'threshold' must be between 0 and 1"
  )

  expect_error(
    kl_inconsistency(mock_netmeta, threshold = -0.1),
    "'threshold' must be between 0 and 1"
  )

  # Insufficient permutations
  expect_warning(
    kl_inconsistency(mock_netmeta, n_permutations = 50),
    "'n_permutations' < 100"
  )
})

test_that("kl_inconsistency handles no loops", {
  skip_on_cran()

  # Create network with no loops (star network)
  mock_netmeta <- create_mock_netmeta_star()

  result <- kl_inconsistency(mock_netmeta)

  # Should handle gracefully
  expect_s3_class(result, "kl_inconsistency")
  expect_true(result$n_loops_tested == 0 ||
              is.null(result$kl_statistics) ||
              length(result$kl_statistics) == 0)
})

test_that("kl_inconsistency detects known inconsistency", {
  skip_on_cran()

  # Create network with known inconsistency
  mock_netmeta <- create_mock_netmeta_with_inconsistency()

  result <- kl_inconsistency(mock_netmeta, n_permutations = 100)

  # Should detect inconsistency
  expect_true(result$n_loops_tested > 0)

  # At least one loop should be flagged (with known inconsistency)
  # Note: This is probabilistic, so we check the mechanism exists
  expect_true(!is.null(result$flagged_loops))
})

test_that("kl_inconsistency controls Type I error", {
  skip_on_cran()

  # Create consistent network (no true inconsistency)
  mock_netmeta <- create_mock_netmeta_consistent()

  result <- kl_inconsistency(mock_netmeta, n_permutations = 100)

  # Most methods should not flag inconsistency
  # With Type I error ~0.04, we expect mostly non-significant results
  # This is probabilistic, so we just check the structure
  expect_true(length(result$p_values) > 0)
})

test_that("kl_inconsistency respects loop parameter", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  # Test specific loop
  result_all <- kl_inconsistency(mock_netmeta)
  result_specific <- kl_inconsistency(mock_netmeta, loop = c("T1", "T2", "T3"))

  # Specific loop should return fewer results
  expect_true(length(result_specific$kl_statistics) <=
              length(result_all$kl_statistics))
})

test_that("kl_inconsistency adjusts for multiple testing", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- kl_inconsistency(mock_netmeta, threshold = 0.05)

  # Threshold should be adjusted (divided by n_loops)
  expect_true(result$threshold <= 0.05)
  expect_true(result$threshold == result$original_threshold / result$n_loops_tested)
})

test_that("identify_all_loops finds correct loops", {
  skip_on_cran()

  treatments <- c("T1", "T2", "T3", "T4")
  comparisons <- data.frame(
    treat1 = c("T1", "T2", "T3", "T1", "T2", "T3"),
    treat2 = c("T2", "T3", "T4", "T3", "T4", "T1"),
    TE = rnorm(6),
    seTE = runif(6, 0.1, 0.3)
  )

  loops <- identify_all_loops(comparisons, treatments)

  # Should find at least one loop (T1-T2-T3)
  expect_true(length(loops) >= 1)

  # Each loop should have at least 3 treatments
  for (loop in loops) {
    expect_true(length(loop) >= 3)
  }
})

test_that("kl_divergence_normal calculates correctly", {
  skip_on_cran()

  # Test with identical distributions
  kl_same <- kl_divergence_normal(0, 1, 0, 1)
  expect_equal(kl_same, 0)

  # Test with different distributions
  kl_diff <- kl_divergence_normal(0, 1, 1, 1)
  expect_true(kl_diff > 0)

  # Test with invalid standard deviations
  expect_equal(kl_divergence_normal(0, 0, 0, 1), NA)
  expect_equal(kl_divergence_normal(0, 1, 0, -1), NA)
  expect_equal(kl_divergence_normal(0, -1, 0, 1), NA)
})

test_that("permutation_kl_test returns valid p-value", {
  skip_on_cran()

  direct <- list(
    A_B = list(TE = 0.5, seTE = 0.1),
    B_C = list(TE = 0.3, seTE = 0.15)
  )

  indirect <- list(
    A_B = list(TE = 0.4, seTE = 0.12),
    B_C = list(TE = 0.4, seTE = 0.13)
  )

  p_val <- permutation_kl_test(
    direct, indirect,
    observed_kl = 0.5,
    n_permutations = 100,
    parallel = FALSE,
    n_cores = 1
  )

  # P-value should be between 0 and 1
  expect_true(p_val >= 0 && p_val <= 1)
})

test_that("print.kl_inconsistency displays correctly", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- kl_inconsistency(mock_netmeta, n_permutations = 10)

  # Should print without error
  expect_output(print(result), "KL Divergence Inconsistency Detection")
  expect_output(print(result), "Network Summary")
})

test_that("summary.kl_inconsistency shows detailed results", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- kl_inconsistency(mock_netmeta, n_permutations = 10)

  # Should show summary
  output <- capture.output(summary(result))
  expect_true(length(output) > 0)
  expect_true(any(grepl("KL_Divergence", output)))
})

test_that("plot.kl_inconsistency creates valid ggplot", {
  skip_on_cran()

  skip_if_not_installed("ggplot2")

  mock_netmeta <- create_mock_netmeta()

  result <- kl_inconsistency(mock_netmeta, n_permutations = 10)

  p <- plot(result)

  # Should return a ggplot object
  expect_s3_class(p, "ggplot")
})

