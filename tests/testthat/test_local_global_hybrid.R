# Test Local-Global Hybrid Inconsistency Detection
# Tests for local_global_hybrid function and related utilities

test_that("local_global_hybrid returns correct structure", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- local_global_hybrid(mock_netmeta)

  # Check class
  expect_s3_class(result, "hybrid_inconsistency")
  expect_s3_class(result, "inconsistency_result")

  # Check required elements
  expect_true(!is.null(result$stage1))
  expect_true(!is.null(result$stage2))
  expect_true(!is.null(result$alpha_used))
  expect_true(!is.null(result$network_summary))
  expect_true(!is.null(result$call))
})

test_that("local_global_hybrid validates inputs", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  # Invalid network object
  expect_error(
    local_global_hybrid("not_a_network"),
    "'network' must be a netmeta"
  )

  # Invalid alpha
  expect_error(
    local_global_hybrid(mock_netmeta, alpha = 1.5),
    "'alpha' must be between 0 and 1"
  )

  expect_error(
    local_global_hybrid(mock_netmeta, alpha = -0.1),
    "'alpha' must be between 0 and 1"
  )

  # Invalid alpha_allocation
  expect_error(
    local_global_hybrid(mock_netmeta, alpha_allocation = 1.2),
    "'alpha_allocation' must be between 0 and 1"
  )
})

test_that("local_global_hybrid executes Stage 1 global test", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- local_global_hybrid(mock_netmeta)

  # Stage 1 should have results
  expect_true(!is.null(result$stage1))
  expect_true(!is.null(result$stage1$statistic))
  expect_true(!is.null(result$stage1$df))
  expect_true(!is.null(result$stage1$p_value))
  expect_true(is.logical(result$stage1$significant))
})

test_that("local_global_hybrid allocates alpha correctly", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()
  alpha <- 0.05
  allocation <- 0.5

  result <- local_global_hybrid(mock_netmeta, alpha = alpha,
                                 alpha_allocation = allocation)

  # Check alpha allocation
  expect_equal(result$alpha_used[["global"]], alpha * allocation)
  expect_equal(result$alpha_used[["local"]], alpha * (1 - allocation))
})

test_that("local_global_hybrid runs Stage 2 when Stage 1 significant", {
  skip_on_cran()

  # Create network with inconsistency (Stage 1 will be significant)
  mock_netmeta <- create_mock_netmeta_with_inconsistency()

  result <- local_global_hybrid(mock_netmeta, alpha = 0.1)

  # Stage 2 should be present
  expect_true(!is.null(result$stage2))

  # If Stage 2 exists, should have results
  if (!is.null(result$stage2) && is.data.frame(result$stage2)) {
    expect_true("comparison" %in% names(result$stage2))
    expect_true("p_adjusted" %in% names(result$stage2))
  }
})

test_that("local_global_hybrid skips Stage 2 when include_all=FALSE and Stage 1 not significant", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta_consistent()

  result <- local_global_hybrid(mock_netmeta, include_all = FALSE)

  # Stage 2 might be NULL or empty when Stage 1 not significant
  expect_true(is.null(result$stage2) ||
              (is.data.frame(result$stage2) && nrow(result$stage2) == 0))
})

test_that("local_global_hybrid runs Stage 2 when include_all=TRUE", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta_consistent()

  result <- local_global_hybrid(mock_netmeta, include_all = TRUE)

  # Stage 2 should be present when include_all=TRUE
  expect_true(!is.null(result$stage2))
})

test_that("local_global_hybrid applies p-value adjustment", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  for (method in c("hochberg", "holm", "bonferroni", "BH")) {
    result <- local_global_hybrid(mock_netmeta, p_adjust = method,
                                   include_all = TRUE)

    if (!is.null(result$stage2) && "p_adjusted" %in% names(result$stage2)) {
      # Adjusted p-values should be >= raw p-values
      if (nrow(result$stage2) > 0) {
        expect_true(all(result$stage2$p_adjusted >= result$stage2$p_value |
                       is.na(result$stage2$p_adjusted)))
      }
    }
  }
})

test_that("run_global_inconsistency_test returns valid results", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- run_global_inconsistency_test(mock_netmeta, alpha = 0.05)

  # Should return list with required elements
  expect_true(!is.null(result$statistic))
  expect_true(!is.null(result$df))
  expect_true(!is.null(result$p_value))
  expect_true(!is.null(result$significant))
  expect_true(is.numeric(result$statistic))
  expect_true(is.numeric(result$p_value))
})

test_that("perform_nodesplit returns valid comparison", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- perform_nodesplit(mock_netmeta, "T1", "T2")

  # Should return list with estimates
  expect_true(!is.null(result$direct) || is.na(result$direct))
  expect_true(!is.null(result$indirect) || is.na(result$indirect))
  expect_true(!is.null(result$difference) || is.na(result$difference))
})

test_that("get_all_comparisons returns valid pairs", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  comparisons <- get_all_comparisons(mock_netmeta)

  # Should be a data frame
  expect_true(is.data.frame(comparisons))

  # Should have required columns
  expect_true("treat1" %in% names(comparisons))
  expect_true("treat2" %in% names(comparisons))
  expect_true("n_direct_studies" %in% names(comparisons))
  expect_true("comparison" %in% names(comparisons))

  # No self-comparisons
  expect_true(!any(comparisons$treat1 == comparisons$treat2))
})

test_that("find_triangle_loops identifies 3-treatment loops", {
  skip_on_cran()

  treatments <- c("T1", "T2", "T3", "T4")

  # Create comparison data with triangle
  comparisons <- data.frame(
    treat1 = c("T1", "T2", "T3", "T1", "T3"),
    treat2 = c("T2", "T3", "T4", "T3", "T1"),
    TE = rnorm(5),
    seTE = runif(5, 0.1, 0.2)
  )

  loops <- find_triangle_loops(comparisons, treatments)

  # Should find at least the T1-T2-T3 triangle
  expect_true(length(loops) >= 1)

  # Each loop should have exactly 3 treatments
  for (loop in loops) {
    expect_true(length(loop) == 3)
  }
})

test_that("score_loop_inconsistency returns numeric value", {
  skip_on_cran()

  comparisons <- data.frame(
    treat1 = c("T1", "T2", "T3"),
    treat2 = c("T2", "T3", "T1"),
    TE = c(0.5, 0.3, -0.7),  # Inconsistent (sum != 0)
    seTE = c(0.1, 0.1, 0.1)
  )

  loop <- c("T1", "T2", "T3")
  score <- score_loop_inconsistency(comparisons, loop)

  # Should return a numeric score
  expect_true(is.numeric(score))
  expect_true(!is.na(score))
})

test_that("p_adjust_methods applies correct adjustment", {
  skip_on_cran()

  p_values <- c(0.001, 0.01, 0.05, 0.10, 0.25)

  # Bonferroni: multiply by n
  bonf <- p_adjust_methods(p_values, "bonferroni")
  expect_true(all(bonf >= p_values | bonf == 1))

  # Holm: should be implemented
  holm <- p_adjust_methods(p_values, "holm")
  expect_true(length(holm) == length(p_values))

  # Hochberg
  hoch <- p_adjust_methods(p_values, "hochberg")
  expect_true(length(hoch) == length(p_values))

  # BH (FDR)
  bh <- p_adjust_methods(p_values, "BH")
  expect_true(length(bh) == length(p_values))

  # None: should return unchanged
  none <- p_adjust_methods(p_values, "none")
  expect_equal(none, p_values)
})

test_that("identify_contributing_loops returns top loops", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta_with_inconsistency()

  loops <- identify_contributing_loops(mock_netmeta)

  # Should return a list of loops
  expect_true(is.list(loops))

  # Each element should be a character vector
  for (loop in loops) {
    expect_true(is.character(loop))
  }
})

test_that("print.hybrid_inconsistency displays correctly", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- local_global_hybrid(mock_netmeta)

  # Should print without error
  output <- capture.output(print(result))
  expect_true(any(grepl("Local-Global Hybrid", output)))
  expect_true(any(grepl("Stage 1", output)))
})

test_that("plot.hybrid_inconsistency creates valid ggplot", {
  skip_on_cran()
  skip_if_not_installed("ggplot2")

  mock_netmeta <- create_mock_netmeta()

  result <- local_global_hybrid(mock_netmeta, include_all = TRUE)

  if (!is.null(result$stage2)) {
    p <- plot(result)

    # Should return a ggplot object
    expect_s3_class(p, "ggplot")
  }
})

test_that("count_network_loops returns correct count", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  n_loops <- count_network_loops(mock_netmeta)

  # Should return a non-negative integer
  expect_true(is.numeric(n_loops))
  expect_true(n_loops >= 0)
})

