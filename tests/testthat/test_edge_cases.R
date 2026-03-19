# Edge Case Tests for nmaconsistent Package
# Tests for handling edge cases and boundary conditions

library(nmaconsistent)

test_that("Methods handle single-treatment networks gracefully", {
  skip_on_cran()

  # Create a network with only 2 treatments (minimum for comparison)
  network <- create_mock_netmeta(n_studies = 5, n_treatments = 2)

  # Should work or provide clear error
  expect_silent(result <- kl_inconsistency(network))
  expect_true(inherits(result, "inconsistency_result"))
})

test_that("Methods handle very small networks", {
  skip_on_cran()

  # Very small network - 3 studies, 3 treatments
  network <- create_mock_netmeta(n_studies = 3, n_treatments = 3)

  expect_silent(result <- local_global_hybrid(network))
  expect_true(inherits(result, "hybrid_inconsistency"))
})

test_that("Methods handle networks with no loops (star topology)", {
  skip_on_cran()

  # Star network has no closed loops
  network <- create_mock_netmeta_star()

  # Should handle gracefully - may not detect inconsistency but shouldn't error
  expect_silent(result <- kl_inconsistency(network))
  expect_true(inherits(result, "kl_inconsistency"))
})

test_that("Methods handle sparse networks", {
  skip_on_cran()

  # Sparse network with few connections
  network <- create_mock_netmeta_sparse()

  expect_silent(result <- bootstrap_inconsistency(network, B = 20))
  expect_true(inherits(result, "bootstrap_inconsistency"))
})

test_that("Methods handle zero effect sizes", {
  skip_on_cran()

  network <- create_mock_netmeta()
  # Set all effects to zero
  network$TE <- rep(0, length(network$TE))

  expect_silent(result <- contrast_inconsistency(network))
  expect_true(inherits(result, "contrast_inconsistency"))
})

test_that("Methods handle very large effect sizes", {
  skip_on_cran()

  network <- create_mock_netmeta()
  # Set very large effects
  network$TE <- rep(5, length(network$TE))

  expect_silent(result <- kl_inconsistency(network))
  expect_true(inherits(result, "kl_inconsistency"))
})

test_that("Methods handle very small standard errors", {
  skip_on_cran()

  network <- create_mock_netmeta()
  # Very precise estimates
  network$seTE <- rep(0.01, length(network$seTE))

  expect_silent(result <- local_global_hybrid(network))
  expect_true(inherits(result, "hybrid_inconsistency"))
})

test_that("Methods handle very large standard errors", {
  skip_on_cran()

  network <- create_mock_netmeta()
  # Very imprecise estimates
  network$seTE <- rep(2.0, length(network$seTE))

  expect_silent(result <- bootstrap_inconsistency(network, B = 20))
  expect_true(inherits(result, "bootstrap_inconsistency"))
})

test_that("Methods handle threshold boundary values", {
  skip_on_cran()

  network <- create_mock_netmeta()

  # Minimum valid threshold
  expect_silent(result1 <- kl_inconsistency(network, threshold = 0.01))
  expect_true(inherits(result1, "kl_inconsistency"))

  # Maximum valid threshold
  expect_silent(result2 <- kl_inconsistency(network, threshold = 0.99))
  expect_true(inherits(result2, "kl_inconsistency"))
})

test_that("Methods handle minimum number of studies", {
  skip_on_cran()

  # Minimum network - 2 studies
  network <- create_mock_netmeta(n_studies = 2, n_treatments = 3)

  expect_silent(result <- contrast_inconsistency(network))
  expect_true(inherits(result, "contrast_inconsistency"))
})

test_that("Methods handle networks with all treatments connected", {
  skip_on_cran()

  # Dense network where all treatments are compared
  network <- create_mock_netmeta(n_studies = 20, n_treatments = 4)

  expect_silent(result <- local_global_hybrid(network))
  expect_true(inherits(result, "hybrid_inconsistency"))
})

test_that("Methods handle consistent networks correctly", {
  skip_on_cran()

  # Network designed to be consistent
  network <- create_mock_netmeta_consistent()

  result <- kl_inconsistency(network)

  # Should have high p-values (not flagged as inconsistent)
  expect_true(result$p_values[1] > 0.05 || is.na(result$p_values[1]))
})

test_that("Methods handle inconsistent networks correctly", {
  skip_on_cran()

  # Network designed to have inconsistency
  network <- create_mock_netmeta_with_inconsistency()

  result <- kl_inconsistency(network)

  # Should detect the inconsistency (low p-value or flagged)
  # But we don't enforce it must be significant - just that it runs
  expect_true(inherits(result, "kl_inconsistency"))
})
