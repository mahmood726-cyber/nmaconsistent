# Integration Tests for nmaconsistent Package
# Tests that verify all methods work together and produce compatible outputs

test_that("all methods return compatible result structures", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  # Run all methods
  results <- list(
    kl = kl_inconsistency(mock_netmeta),
    hybrid = local_global_hybrid(mock_netmeta),
    bootstrap = bootstrap_inconsistency(mock_netmeta, B = 30),
    contrast = contrast_inconsistency(mock_netmeta),
    gnn = gnn_inconsistency(mock_netmeta)
  )

  # All should inherit from inconsistency_result
  for (name in names(results)) {
    result <- results[[name]]
    expect_s3_class(result, "inconsistency_result",
                   info = sprintf("Method %s", name))
  }
})

test_that("all methods have p_values or equivalent", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  results <- list(
    kl = kl_inconsistency(mock_netmeta),
    hybrid = local_global_hybrid(mock_netmeta, include_all = TRUE),
    bootstrap = bootstrap_inconsistency(mock_netmeta, B = 30),
    contrast = contrast_inconsistency(mock_netmeta),
    gnn = gnn_inconsistency(mock_netmeta)
  )

  # Check each has a way to assess significance
  expect_true(!is.null(results$kl$p_values))
  expect_true(!is.null(results$hybrid$stage1$p_value))
  expect_true(!is.null(results$bootstrap$p_value))
  expect_true(!is.null(results$contrast$inconsistency_estimates$p_value))
  expect_true(!is.null(results$gnn$probabilities))
})

test_that("all methods can identify flagged comparisons/loops", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  results <- list(
    kl = kl_inconsistency(mock_netmeta),
    hybrid = local_global_hybrid(mock_netmeta),
    bootstrap = bootstrap_inconsistency(mock_netmeta, B = 30),
    contrast = contrast_inconsistency(mock_netmeta),
    gnn = gnn_inconsistency(mock_netmeta)
  )

  # Each should have a way to get flagged items
  expect_true("flagged_loops" %in% names(results$kl) ||
              is.character(results$kl$flagged_loops))
  expect_true("significant_comparisons" %in% names(results$hybrid))
  expect_true(is.logical(results$bootstrap$significant))
  expect_true("flagged_contrasts" %in% names(results$contrast))
  expect_true("flagged_comparisons" %in% names(results$gnn))
})

test_that("all methods have print methods", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  results <- list(
    kl = kl_inconsistency(mock_netmeta),
    hybrid = local_global_hybrid(mock_netmeta),
    bootstrap = bootstrap_inconsistency(mock_netmeta, B = 30),
    contrast = contrast_inconsistency(mock_netmeta),
    gnn = gnn_inconsistency(mock_netmeta)
  )

  for (name in names(results)) {
    expect_output(print(results[[name]]),
                  class(results[[name]])[1],
                  info = sprintf("print.%s", name))
  }
})

test_that("all methods have plot methods", {
  skip_on_cran()
  skip_if_not_installed("ggplot2")

  mock_netmeta <- create_mock_netmeta()

  results <- list(
    kl = kl_inconsistency(mock_netmeta),
    hybrid = local_global_hybrid(mock_netmeta, include_all = TRUE),
    bootstrap = bootstrap_inconsistency(mock_netmeta, B = 30),
    contrast = contrast_inconsistency(mock_netmeta),
    gnn = gnn_inconsistency(mock_netmeta)
  )

  for (name in names(results)) {
    p <- plot(results[[name]])
    expect_s3_class(p, "ggplot",
                   info = sprintf("plot.%s", name))
  }
})

test_that("methods work on different network sizes", {
  skip_on_cran()

  # Small network
  small_netmeta <- create_mock_netmeta_small()
  result_small <- kl_inconsistency(small_netmeta)
  expect_s3_class(result_small, "kl_inconsistency")

  # Medium network
  medium_netmeta <- create_mock_netmeta()
  result_medium <- kl_inconsistency(medium_netmeta)
  expect_s3_class(result_medium, "kl_inconsistency")

  # Large network
  large_netmeta <- create_mock_netmeta_large()
  result_large <- kl_inconsistency(large_netmeta)
  expect_s3_class(result_large, "kl_inconsistency")
})

test_that("methods handle sparse networks", {
  skip_on_cran()

  sparse_netmeta <- create_mock_netmeta_sparse()

  result <- kl_inconsistency(sparse_netmeta)

  # Should still return valid result
  expect_s3_class(result, "kl_inconsistency")
})

test_that("methods handle star networks (no loops)", {
  skip_on_cran()

  star_netmeta <- create_mock_netmeta_star()

  result <- kl_inconsistency(star_netmeta)

  # Should handle gracefully
  expect_s3_class(result, "kl_inconsistency")
})

test_that("methods produce reproducible results with same seed", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  set.seed(12345)
  result1 <- bootstrap_inconsistency(mock_netmeta, B = 30, seed = 12345)

  set.seed(12345)
  result2 <- bootstrap_inconsistency(mock_netmeta, B = 30, seed = 12345)

  # Results should be identical
  expect_equal(result1$observed_statistic, result2$observed_statistic)
})

test_that("compare_inconsistency_methods works", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  # This function should exist and work
  methods_to_test <- c("kl_divergence", "bootstrap")

  result <- compare_inconsistency_methods(
    datasets = list(mock = mock_netmeta),
    methods = methods_to_test,
    metrics = c("power", "runtime")
  )

  # Should return some result structure
  expect_true(!is.null(result))
})

test_that("simulation_validation generates valid scenarios", {
  skip_on_cran()

  scenarios <- generate_scenarios(10, seed = 123)

  # Should be a data frame
  expect_true(is.data.frame(scenarios))

  # Should have required columns
  required_cols <- c("scenario_id", "topology", "pattern", "magnitude")
  expect_true(all(required_cols %in% names(scenarios)))

  # Should have correct number of rows
  expect_equal(nrow(scenarios), 10)
})

test_that("validate_real_data works with mock data", {
  skip_on_cran()

  # Create mock dataset
  datasets <- list(
    mock = create_mock_network_data()
  )

  result <- validate_real_data(
    datasets = "mock",
    methods = c("kl_divergence"),
    output_dir = tempdir()
  )

  # Should return a result
  expect_s3_class(result, "real_data_validation")
})

test_that("enhanced_bakeoff runs with minimal config", {
  skip_on_cran()

  result <- run_enhanced_bakeoff(
    datasets = list(mock = create_mock_network_data()),
    packages = "netmeta",
    inconsistency_methods = c("kl_divergence"),
    output_dir = tempdir(),
    parallel = FALSE
  )

  # Should return a result
  expect_s3_class(result, "enhanced_bakeoff")
})

test_that("all methods handle NA values gracefully", {
  skip_on_cran()

  # Create network with some NA values
  mock_netmeta <- create_mock_netmeta_with_na()

  # Methods should not crash
  expect_s3_class(kl_inconsistency(mock_netmeta), "kl_inconsistency")
  expect_s3_class(bootstrap_inconsistency(mock_netmeta, B = 20),
                 "bootstrap_inconsistency")
})

test_that("network features extraction is consistent", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  features1 <- extract_network_features(mock_netmeta)
  features2 <- extract_network_features(mock_netmeta)

  # Should be identical
  expect_equal(features1$treatments, features2$treatments)
  expect_equal(features1$graph_info, features2$graph_info)
})

