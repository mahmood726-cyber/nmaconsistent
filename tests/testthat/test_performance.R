# Performance Tests for nmaconsistent


# Skip performance tests on CRAN or if not explicitly requested
skip_on_cran()

# Only run if ENABLE_PERFORMANCE_TESTS is set
if (Sys.getenv("ENABLE_PERFORMANCE_TESTS") != "true") {
  skip("Set ENABLE_PERFORMANCE_TESTS=true to run performance tests")
}

test_that("KL divergence completes within time limits", {
  skip_if_not_installed("nmaconsistent")
  library(nmaconsistent)

  # Create test network
  network <- create_mock_netmeta(n_studies = 20, n_treatments = 4)

  # Time the function
  start_time <- Sys.time()
  result <- kl_inconsistency(network)
  end_time <- Sys.time()

  elapsed <- as.numeric(difftime(end_time, start_time, units = "secs"))

  # Should complete in less than 5 seconds
  expect_lt(elapsed, 5,
            info = sprintf("KL divergence took %.2f seconds", elapsed))
})

test_that("Local-global hybrid completes within time limits", {
  skip_if_not_installed("nmaconsistent")
  library(nmaconsistent)

  network <- create_mock_netmeta(n_studies = 20, n_treatments = 4)

  start_time <- Sys.time()
  result <- local_global_hybrid(network)
  end_time <- Sys.time()

  elapsed <- as.numeric(difftime(end_time, start_time, units = "secs"))

  expect_lt(elapsed, 5,
            info = sprintf("Hybrid method took %.2f seconds", elapsed))
})

test_that("Bootstrap completes within reasonable time", {
  skip_if_not_installed("nmaconsistent")
  library(nmaconsistent)

  network <- create_mock_netmeta(n_studies = 15, n_treatments = 3)

  # Use fewer iterations for testing
  start_time <- Sys.time()
  result <- bootstrap_inconsistency(network, B = 50)
  end_time <- Sys.time()

  elapsed <- as.numeric(difftime(end_time, start_time, units = "secs"))

  # With B=50, should complete in less than 10 seconds
  expect_lt(elapsed, 10,
            info = sprintf("Bootstrap (B=50) took %.2f seconds", elapsed))
})

test_that("Contrast-based method completes within time limits", {
  skip_if_not_installed("nmaconsistent")
  library(nmaconsistent)

  network <- create_mock_netmeta(n_studies = 20, n_treatments = 4)

  start_time <- Sys.time()
  result <- contrast_inconsistency(network)
  end_time <- Sys.time()

  elapsed <- as.numeric(difftime(end_time, start_time, units = "secs"))

  expect_lt(elapsed, 5,
            info = sprintf("Contrast-based took %.2f seconds", elapsed))
})

test_that("compare_all_methods completes within time limits", {
  skip_if_not_installed("nmaconsistent")
  library(nmaconsistent)

  network <- create_mock_netmeta(n_studies = 15, n_treatments = 3)

  start_time <- Sys.time()
  result <- compare_all_methods(
    network,
    methods = c("kl_divergence", "local_global_hybrid", "contrast_based"),
    bootstrap_replications = 50
  )
  end_time <- Sys.time()

  elapsed <- as.numeric(difftime(end_time, start_time, units = "secs"))

  # All methods should complete in less than 30 seconds
  expect_lt(elapsed, 30,
            info = sprintf("compare_all_methods took %.2f seconds", elapsed))
})

test_that("Methods scale reasonably with network size", {
  skip_if_not_installed("nmaconsistent")
  library(nmaconsistent)

  # Test small, medium, large networks
  sizes <- c(10, 20, 30)
  times <- numeric(length(sizes))

  for (i in seq_along(sizes)) {
    network <- create_mock_netmeta(n_studies = sizes[i], n_treatments = 4)

    start_time <- Sys.time()
    result <- kl_inconsistency(network)
    end_time <- Sys.time()

    times[i] <- as.numeric(difftime(end_time, start_time, units = "secs"))
  }

  # Time should not increase exponentially
  # (i.e., large network shouldn't take >10x longer than small)
  expect_lt(times[3] / times[1], 10,
            info = sprintf("Scaling ratio: %.2f (small: %.2fs, large: %.2fs)",
                          times[3] / times[1], times[1], times[3]))
})

test_that("Memory usage is reasonable", {
  skip_if_not_installed("nmaconsistent")
  skip_if_not_installed("pryr")

  library(nmaconsistent)
  library(pryr)

  network <- create_mock_netmeta(n_studies = 20, n_treatments = 4)

  # Measure memory before
  mem_before <- pryr::mem_used()$reset

  # Run method
  result <- kl_inconsistency(network)

  # Measure memory after
  mem_after <- pryr::mem_used()$reset

  mem_used <- (mem_after - mem_before) / 1024^2  # Convert to MB

  # Should use less than 100 MB for typical network
  expect_lt(mem_used, 100,
            info = sprintf("Memory used: %.2f MB", mem_used))
})

test_that("Functions handle edge cases efficiently", {
  skip_if_not_installed("nmaconsistent")
  library(nmaconsistent)

  # Test with minimal network
  minimal_network <- create_mock_netmeta(n_studies = 3, n_treatments = 3)

  start_time <- Sys.time()
  result <- kl_inconsistency(minimal_network)
  end_time <- Sys.time()

  elapsed <- as.numeric(difftime(end_time, start_time, units = "secs"))

  # Should still complete quickly
  expect_lt(elapsed, 2,
            info = sprintf("Minimal network took %.2f seconds", elapsed))
})
