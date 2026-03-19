# Test Bootstrap Inconsistency Detection
# Tests for bootstrap_inconsistency function and related utilities

library(nmaconsistent)

test_that("bootstrap_inconsistency returns correct structure", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- bootstrap_inconsistency(mock_netmeta, B = 50)

  # Check class
  expect_s3_class(result, "bootstrap_inconsistency")
  expect_s3_class(result, "inconsistency_result")

  # Check required elements
  expect_true(!is.null(result$observed_statistic))
  expect_true(!is.null(result$bootstrap_distribution))
  expect_true(!is.null(result$ci_lower))
  expect_true(!is.null(result$ci_upper))
  expect_true(!is.null(result$p_value))
  expect_true(!is.null(result$significant))
  expect_true(!is.null(result$stability_index))
})

test_that("bootstrap_inconsistency validates inputs", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  # Invalid network object
  expect_error(
    bootstrap_inconsistency("not_a_network"),
    "'network' must be a netmeta"
  )

  # Invalid confidence level
  expect_error(
    bootstrap_inconsistency(mock_netmeta, conf_level = 1.5),
    "must be between 0 and 1"
  )

  # Too few bootstrap replications
  expect_warning(
    bootstrap_inconsistency(mock_netmeta, B = 50),
    "'B' < 100"
  )
})

test_that("bootstrap_inconsistency calculates valid confidence interval", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- bootstrap_inconsistency(mock_netmeta, B = 50, conf_level = 0.95)

  # CI should be numeric
  expect_true(is.numeric(result$ci_lower))
  expect_true(is.numeric(result$ci_upper))

  # Lower should be <= upper
  expect_true(result$ci_lower <= result$ci_upper)

  # CI should contain observed value
  expect_true(result$observed_statistic >= result$ci_lower -
              1e-6)  # Small tolerance for numerical error
})

test_that("bootstrap_inconsistency calculates valid p-value", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- bootstrap_inconsistency(mock_netmeta, B = 50)

  # P-value should be between 0 and 1
  expect_true(result$p_value >= 0 && result$p_value <= 1)
})

test_that("bootstrap_inconsistency calculates stability index", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- bootstrap_inconsistency(mock_netmeta, B = 50)

  # Stability index should be between 0 and 1
  expect_true(result$stability_index >= 0 && result$stability_index <= 1)
})

test_that("bootstrap_inconsistency handles different inconsistency types", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  for (type in c("global", "loop", "comparison")) {
    result <- bootstrap_inconsistency(mock_netmeta, B = 30,
                                       inconsistency_type = type)

    expect_s3_class(result, "bootstrap_inconsistency")
    expect_equal(result$inconsistency_type, type)
  }
})

test_that("bootstrap_inconsistency handles different boot_methods", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  for (method in c("nonparametric", "parametric", "wild")) {
    result <- bootstrap_inconsistency(mock_netmeta, B = 30,
                                       boot_method = method)

    expect_s3_class(result, "bootstrap_inconsistency")
    expect_equal(result$boot_method, method)
  }
})

test_that("calculate_observed_inconsistency returns valid statistic", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  for (type in c("global", "loop", "comparison")) {
    stat <- calculate_observed_inconsistency(mock_netmeta, type)

    # Should return a numeric value
    expect_true(is.numeric(stat))
    expect_true(!is.na(stat) || stat == 0)
  }
})

test_that("refit_nma_model refits on bootstrap data", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  # Create bootstrap data by resampling studies
  studies <- mock_netmeta$studlab
  boot_studies <- sample(studies, length(studies), replace = TRUE)

  boot_data <- do.call(rbind, lapply(boot_studies, function(s) {
    mock_netmeta[mock_netmeta$studlab == s, ]
  }))

  boot_fit <- refit_nma_model(boot_data, mock_netmeta)

  # Should return a netmeta-like object
  expect_s3_class(boot_fit, "netmeta")
})

test_that("interpret_stability_index returns valid interpretation", {
  skip_on_cran()

  # Test different index values
  expect_equal(interpret_stability(0.9), "Highly stable inconsistency")
  expect_equal(interpret_stability(0.7), "Moderately stable inconsistency")
  expect_equal(interpret_stability(0.5), "Uncertain - inconsistency may be unstable")
  expect_equal(interpret_stability(0.2), "Unstable - inconsistency may be due to chance")
  expect_equal(interpret_stability(NA), "Unknown")
})

test_that("ci_bootstrap calculates different CI types", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()
  result <- bootstrap_inconsistency(mock_netmeta, B = 50)

  # Test different methods
  for (method in c("percentile", "basic", "bc")) {
    ci <- ci_bootstrap(result, method = method)

    # Should return lower and upper bounds
    expect_true(!is.null(ci$lower))
    expect_true(!is.null(ci$upper))
    expect_true(ci$lower <= ci$upper)
  }
})

test_that("print.bootstrap_inconsistency displays correctly", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- bootstrap_inconsistency(mock_netmeta, B = 50)

  output <- capture.output(print(result))
  expect_true(any(grepl("Bootstrap Inconsistency Detection", output)))
  expect_true(any(grepl("Bootstrap Settings", output)))
  expect_true(any(grepl("Results", output)))
  expect_true(any(grepl("Stability Assessment", output)))
})

test_that("summary.bootstrap_inconsistency shows detailed results", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- bootstrap_inconsistency(mock_netmeta, B = 50)

  output <- capture.output(summary(result))
  expect_true(length(output) > 0)
  expect_true(any(grepl("Detailed Bootstrap", output)))
})

test_that("plot.bootstrap_inconsistency creates valid ggplot", {
  skip_on_cran()
  skip_if_not_installed("ggplot2")

  mock_netmeta <- create_mock_netmeta()

  result <- bootstrap_inconsistency(mock_netmeta, B = 50)

  p <- plot(result)

  expect_s3_class(p, "ggplot")
})

test_that("plot.bootstrap_inconsistency respects parameters", {
  skip_on_cran()
  skip_if_not_installed("ggplot2")

  mock_netmeta <- create_mock_netmeta()

  result <- bootstrap_inconsistency(mock_netmeta, B = 50)

  # Test with and without density
  p1 <- plot(result, show_density = TRUE)
  p2 <- plot(result, show_density = FALSE)

  expect_s3_class(p1, "ggplot")
  expect_s3_class(p2, "ggplot")

  # Test with different bins
  p3 <- plot(result, bins = 20)
  expect_s3_class(p3, "ggplot")
})

