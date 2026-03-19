# Test Contrast-Based Inconsistency Model
# Tests for contrast_inconsistency function and related utilities

test_that("contrast_inconsistency returns correct structure", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- contrast_inconsistency(mock_netmeta)

  # Check class
  expect_s3_class(result, "contrast_inconsistency")
  expect_s3_class(result, "inconsistency_result")

  # Check required elements
  expect_true(!is.null(result$inconsistency_estimates))
  expect_true(!is.null(result$flagged_contrasts))
  expect_true(!is.null(result$model_fit))
  expect_true(!is.null(result$estimation_method))
  expect_true(!is.null(result$network_summary))
  expect_true(!is.null(result$call))
})

test_that("contrast_inconsistency validates inputs", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  # Invalid network object
  expect_error(
    contrast_inconsistency("not_a_network"),
    "'network' must be a netmeta"
  )

  # Invalid estimation method
  expect_error(
    contrast_inconsistency(mock_netmeta, estimation_method = "invalid"),
    "'estimation_method' must be"
  )
})

test_that("contrast_inconsistency supports both estimation methods", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  for (method in c("frequentist", "bayesian")) {
    if (method == "bayesian") {
      skip("Skipping Bayesian tests (requires rstan)")
    }

    result <- contrast_inconsistency(mock_netmeta,
                                      estimation_method = method)

    expect_s3_class(result, "contrast_inconsistency")
    expect_equal(result$estimation_method, method)
  }
})

test_that("contrast_inconsistency estimates dataframe has correct columns", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- contrast_inconsistency(mock_netmeta)

  estimates <- result$inconsistency_estimates

  # Check required columns
  required_cols <- c("contrast", "estimate", "se", "z_statistic",
                     "p_value", "ci_lower", "ci_upper", "significant")
  expect_true(all(required_cols %in% names(estimates)))
})

test_that("contrast_inconsistency calculates valid estimates", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- contrast_inconsistency(mock_netmeta)

  estimates <- result$inconsistency_estimates

  if (nrow(estimates) > 0) {
    # Estimates should be numeric
    expect_true(is.numeric(estimates$estimate))
    expect_true(is.numeric(estimates$se))
    expect_true(all(estimates$se >= 0 | is.na(estimates$se)))

    # P-values should be valid
    expect_true(all(estimates$p_value >= 0 & estimates$p_value <= 1 |
                     is.na(estimates$p_value)))

    # CI should be valid
    expect_true(all(estimates$ci_lower <= estimates$ci_upper |
                     is.na(estimates$ci_lower) | is.na(estimates$ci_upper)))
  }
})

test_that("contrast_inconsistency calculates model fit metrics", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- contrast_inconsistency(mock_netmeta)

  model_fit <- result$model_fit

  # Check model fit elements
  expect_true(!is.null(model_fit$deviance_consistency))
  expect_true(!is.null(model_fit$deviance_inconsistency))
  expect_true(!is.null(model_fit$lr_statistic))
  expect_true(!is.null(model_fit$lr_p_value))
  expect_true(!is.null(model_fit$preferred_model))
})

test_that("contrast_inconsistency respects threshold parameter", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- contrast_inconsistency(mock_netmeta, threshold = 0.10)

  estimates <- result$inconsistency_estimates

  # Flagged contrasts should have p_value < threshold
  if (any(estimates$significant)) {
    flagged <- estimates[estimates$significant, ]
    expect_true(all(flagged$p_value < 0.10))
  }
})

test_that("get_all_contrasts returns valid pairs", {
  skip_on_cran()

  treatments <- c("T1", "T2", "T3", "T4")

  contrasts <- get_all_contrasts(treatments)

  # Should be a data frame
  expect_true(is.data.frame(contrasts))

  # Should have required columns
  expect_true("contrast" %in% names(contrasts))
  expect_true("treat1" %in% names(contrasts))
  expect_true("treat2" %in% names(contrasts))
  expect_true("n_direct_studies" %in% names(contrasts))

  # No self-comparisons
  expect_true(!any(contrasts$treat1 == contrasts$treat2))

  # Contrast names should be consistent
  for (i in seq_len(nrow(contrasts))) {
    pair <- sort(c(contrasts$treat1[i], contrasts$treat2[i]))
    expect_equal(contrasts$contrast[i], paste(pair, collapse = "-"))
  }
})

test_that("extract_consistency_estimates returns valid results", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  consistency <- extract_consistency_estimates(
    mock_netmeta,
    c("T1", "T2", "T3", "T4")
  )

  # Should return a list
  expect_true(is.list(consistency))

  # Should have TE matrix
  expect_true(!is.null(consistency$TE))

  # Should have treatments
  expect_true(!is.null(consistency$treatments))
})

test_that("build_inconsistency_design_matrix creates valid matrix", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  consistency_fit <- extract_consistency_estimates(
    mock_netmeta,
    c("T1", "T2", "T3", "T4")
  )

  design_result <- build_inconsistency_design_matrix(
    mock_netmeta,
    consistency_fit,
    get_all_contrasts(c("T1", "T2", "T3", "T4"))$contrast,
    use_constraints = TRUE,
    scale_effects = FALSE
  )

  # Should return list with required elements
  expect_true(!is.null(design_result$design_matrix))
  expect_true(!is.null(design_result$outcome_vector))
  expect_true(!is.null(design_result$weight_matrix))

  # Design matrix dimensions
  expect_true(nrow(design_result$design_matrix) == length(mock_netmeta$TE))
})

test_that("calculate_model_fit_comparison returns valid metrics", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  consistency_fit <- extract_consistency_estimates(
    mock_netmeta,
    c("T1", "T2", "T3", "T4")
  )

  # Create mock inconsistency estimates
  inconsistency_estimates <- data.frame(
    contrast = "T1-T2",
    estimate = 0.3,
    se = 0.1,
    z_statistic = 3,
    p_value = 0.001,
    ci_lower = 0.1,
    ci_upper = 0.5,
    significant = TRUE
  )

  model_fit <- calculate_model_fit_comparison(
    mock_netmeta,
    consistency_fit,
    inconsistency_estimates,
    n_params_inconsistency = 1
  )

  # Should have required elements
  expect_true(!is.null(model_fit$lr_statistic))
  expect_true(!is.null(model_fit$lr_p_value))
  expect_true(!is.null(model_fit$aic_consistency))
  expect_true(!is.null(model_fit$bic_consistency))
  expect_true(!is.null(model_fit$preferred_model))
})

test_that("print.contrast_inconsistency displays correctly", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- contrast_inconsistency(mock_netmeta)

  output <- capture.output(print(result))
  expect_true(any(grepl("Contrast-Based Inconsistency", output)))
  expect_true(any(grepl("Model Settings", output)))
  expect_true(any(grepl("Model Comparison", output)))
})

test_that("summary.contrast_inconsistency shows detailed results", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- contrast_inconsistency(mock_netmeta)

  output <- capture.output(summary(result))
  expect_true(length(output) > 0)
  expect_true(any(grepl("Detailed Contrast-Based", output)))
})

test_that("plot.contrast_inconsistency creates valid ggplot", {
  skip_on_cran()
  skip_if_not_installed("ggplot2")

  mock_netmeta <- create_mock_netmeta()

  result <- contrast_inconsistency(mock_netmeta)

  p <- plot(result)

  expect_s3_class(p, "ggplot")
})

test_that("plot.contrast_inconsistency respects sorting", {
  skip_on_cran()
  skip_if_not_installed("ggplot2")

  mock_netmeta <- create_mock_netmeta()

  result <- contrast_inconsistency(mock_netmeta)

  for (sort_by in c("estimate", "p_value", "name")) {
    p <- plot(result, sort_by = sort_by)
    expect_s3_class(p, "ggplot")
  }
})

test_that("plot.contrast_inconsistency respects top_n parameter", {
  skip_on_cran()
  skip_if_not_installed("ggplot2")

  mock_netmeta <- create_mock_netmeta()

  result <- contrast_inconsistency(mock_netmeta)

  p1 <- plot(result, top_n = 5)
  p2 <- plot(result, top_n = NULL)

  expect_s3_class(p1, "ggplot")
  expect_s3_class(p2, "ggplot")
})

