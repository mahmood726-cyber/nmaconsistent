# Error Handling Tests for nmaconsistent Package
# Tests that proper errors are thrown for invalid inputs

library(nmaconsistent)

test_that("kl_inconsistency provides clear error for non-netmeta objects", {
  skip_on_cran()

  # Test with various invalid inputs
  fake_data <- data.frame(x = 1:10)

  # Should give helpful error message
  expect_error(
    kl_inconsistency(fake_data),
    "netmeta"
  )
})

test_that("local_global_hybrid provides clear error for non-netmeta objects", {
  skip_on_cran()

  fake_data <- data.frame(x = 1:10)

  expect_error(
    local_global_hybrid(fake_data),
    "netmeta"
  )
})

test_that("bootstrap_inconsistency provides clear error for non-netmeta objects", {
  skip_on_cran()

  fake_data <- data.frame(x = 1:10)

  expect_error(
    bootstrap_inconsistency(fake_data),
    "netmeta"
  )
})

test_that("contrast_inconsistency provides clear error for non-netmeta objects", {
  skip_on_cran()

  fake_data <- data.frame(x = 1:10)

  expect_error(
    contrast_inconsistency(fake_data),
    "netmeta"
  )
})

test_that("kl_inconsistency validates threshold parameter", {
  skip_on_cran()

  network <- create_mock_netmeta()

  # Negative threshold
  expect_error(
    kl_inconsistency(network, threshold = -0.1),
    "between 0 and 1"
  )

  # Threshold > 1
  expect_error(
    kl_inconsistency(network, threshold = 1.5),
    "between 0 and 1"
  )

  # Non-numeric threshold
  expect_error(
    kl_inconsistency(network, threshold = "invalid"),
    "single numeric value"
  )
})

test_that("kl_inconsistency validates loop parameter", {
  skip_on_cran()

  network <- create_mock_netmeta()

  # Loop with too few treatments
  expect_error(
    kl_inconsistency(network, loop = c("T1", "T2")),
    ">=3 elements"
  )

  # Loop with non-character input
  expect_error(
    kl_inconsistency(network, loop = c(1, 2, 3)),
    "character vector"
  )
})

test_that("bootstrap_inconsistency validates B parameter", {
  skip_on_cran()

  network <- create_mock_netmeta()

  # Zero bootstrap samples
  expect_error(
    bootstrap_inconsistency(network, B = 0),
    "positive integer"
  )

  # Negative B
  expect_error(
    bootstrap_inconsistency(network, B = -10),
    "positive integer"
  )

  # Non-integer B
  expect_error(
    bootstrap_inconsistency(network, B = 100.5),
    "integer"
  )
})

test_that("methods handle NULL network gracefully", {
  skip_on_cran()

  # Should provide clear error, not segfault
  expect_error(
    kl_inconsistency(NULL),
    "netmeta"
  )

  expect_error(
    local_global_hybrid(NULL),
    "netmeta"
  )
})

test_that("methods handle empty list gracefully", {
  skip_on_cran()

  expect_error(
    kl_inconsistency(list()),
    "netmeta"
  )
})

test_that("methods handle list with wrong structure gracefully", {
  skip_on_cran()

  fake_list <- list(
    studlab = c("S1", "S2"),
    treat1 = c("A", "B"),
    treat2 = c("B", "C")
  )

  expect_error(
    kl_inconsistency(fake_list),
    "netmeta"
  )
})

test_that("contrast_inconsistency validates estimation method", {
  skip_on_cran()

  network <- create_mock_netmeta()

  # Invalid method
  expect_error(
    contrast_inconsistency(network, method = "invalid_method"),
    "method"
  )
})

test_that("gnn_inconsistency handles missing trained model gracefully", {
  skip_on_cran()

  network <- create_mock_netmeta()

  # Should work with heuristic method even without trained model
  expect_silent(result <- gnn_inconsistency(network))
  expect_true(inherits(result, "gnn_inconsistency"))
})

test_that("bayesian_ppp_inconsistency validates stanfit object", {
  skip_on_cran()

  # Should error with non-stanfit object
  expect_error(
    bayesian_ppp_inconsistency("not_a_stanfit", create_mock_network_data()),
    "stanfit"
  )
})

test_that("compare_all_methods handles empty results gracefully", {
  skip_on_cran()

  network <- create_mock_netmeta()

  # Should not error even if some methods fail
  expect_silent(results <- compare_all_methods(
    network,
    methods = c("kl_divergence", "contrast")
  ))

  # Should return a list with results
  expect_true(is.list(results))
})

test_that("methods handle networks with missing TE values gracefully", {
  skip_on_cran()

  network <- create_mock_netmeta_with_na()

  # Should handle NA values appropriately
  expect_silent(result <- kl_inconsistency(network))
  expect_true(inherits(result, "kl_inconsistency"))
})

test_that("recommend_method provides recommendation for valid network", {
  skip_on_cran()

  network <- create_mock_netmeta()

  # Should provide a recommendation
  expect_silent(rec <- recommend_method(network))
  expect_true(is.character(rec) || is.list(rec))
})

test_that("plot methods handle empty results gracefully", {
  skip_on_cran()
  skip_if_not_installed("ggplot2")

  # Create minimal result object
  empty_result <- list(
    kl_statistics = numeric(0),
    p_values = numeric(0),
    flagged_loops = character(0),
    call = match.call()
  )
  class(empty_result) <- c("kl_inconsistency", "inconsistency_result")

  # Should not error
  expect_silent(p <- plot(empty_result))
  expect_true(inherits(p, "ggplot"))
})
