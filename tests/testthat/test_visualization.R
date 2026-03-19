# Visualization Tests for nmaconsistent

test_that("plot_method_comparison works correctly", {
  skip_on_cran()
  library(nmaconsistent)

  # Create mock results
  results <- list(
    kl = list(
      detected = TRUE,
      p_value = 0.02,
      runtime = 1.2,
      localized = TRUE
    ),
    hybrid = list(
      detected = FALSE,
      p_value = 0.15,
      runtime = 0.9,
      localized = FALSE
    ),
    bootstrap = list(
      detected = TRUE,
      p_value = 0.04,
      runtime = 4.5,
      localized = FALSE
    )
  )

  # Create plot
  p <- plot_method_comparison(results, network_name = "Test Network")

  # Check return type
  expect_true(inherits(p, "ggplot"))
  expect_true(inherits(p, "gg"))
})

test_that("plot_inconsistency_heatmap works correctly", {
  skip_on_cran()
  library(nmaconsistent)

  # Create mock contrast result
  result <- list(
    inconsistency_estimates = data.frame(
      comparison = c("A vs B", "B vs C", "A vs C", "C vs D"),
      p_value = c(0.02, 0.45, 0.03, 0.67),
      significant = c(TRUE, FALSE, TRUE, FALSE),
      stringsAsFactors = FALSE
    )
  )

  # Create plot
  p <- plot_inconsistency_heatmap(result)

  # Check return type
  expect_true(inherits(p, "ggplot"))
  expect_true(inherits(p, "gg"))
})

test_that("plot_network_with_inconsistency works correctly", {
  skip_on_cran()
  skip_if_not_installed("netmeta")
  library(nmaconsistent)
  library(netmeta)

  # Create test network
  network <- create_mock_netmeta(n_studies = 10, n_treatments = 4)

  # Create mock result with flagged comparison
  result <- list(
    flagged_loops = c("A-B-C"),
    significant_comparisons = c("A vs B")
  )

  # Create plot
  p <- plot_network_with_inconsistency(network, result)

  # Check return type
  expect_true(inherits(p, "ggplot"))
  expect_true(inherits(p, "gg"))
})

test_that("plot_validation_results works correctly", {
  skip_on_cran()
  library(nmaconsistent)

  # Create mock validation results
  validation_results <- list(
    performance = data.frame(
      method = c("KL Divergence", "Hybrid", "Bootstrap"),
      power = c(0.82, 0.78, 0.75),
      type_I_error = c(0.04, 0.05, 0.06),
      mean_runtime = c(1.2, 0.9, 4.5),
      stringsAsFactors = FALSE
    )
  )

  # Create plot
  p <- plot_validation_results(validation_results)

  # Check return type
  expect_true(inherits(p, "ggplot"))
  expect_true(inherits(p, "gg"))
})

test_that("create_comparison_report works correctly", {
  skip_on_cran()
  library(nmaconsistent)

  # Create mock results
  results <- list(
    kl = list(detected = TRUE, p_value = 0.02, runtime = 1.2),
    hybrid = list(detected = FALSE, p_value = 0.15, runtime = 0.9)
  )

  # Create report
  report <- create_comparison_report(results, network_name = "Test")

  # Check return type
  expect_true(inherits(report, "patchwork"))
  expect_true(inherits(report, "gg"))
  expect_true(inherits(report, "ggplot"))
})

test_that("Plots handle empty results gracefully", {
  skip_on_cran()
  library(nmaconsistent)

  # Empty results
  empty_results <- list()

  # Should not error
  expect_silent(p <- plot_method_comparison(empty_results))
  expect_true(inherits(p, "ggplot"))
})

test_that("Plots handle NULL values gracefully", {
  skip_on_cran()
  library(nmaconsistent)

  # Results with NULL values
  results <- list(
    kl = list(detected = NA, p_value = NA, runtime = NA),
    hybrid = list(detected = TRUE, p_value = 0.03, runtime = 1.0)
  )

  # Should not error
  expect_silent(p <- plot_method_comparison(results))
  expect_true(inherits(p, "ggplot"))
})
