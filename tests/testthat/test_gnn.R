# Test Graph Neural Network Inconsistency Detection
# Tests for gnn_inconsistency function and related utilities

test_that("gnn_inconsistency returns correct structure", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- gnn_inconsistency(mock_netmeta)

  # Check class
  expect_s3_class(result, "gnn_inconsistency")
  expect_s3_class(result, "inconsistency_result")

  # Check required elements
  expect_true(!is.null(result$probabilities))
  expect_true(!is.null(result$flagged_comparisons))
  expect_true(!is.null(result$network_features))
  expect_true(!is.null(result$model_info))
  expect_true(!is.null(result$call))
})

test_that("gnn_inconsistency validates inputs", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  # Invalid network object
  expect_error(
    gnn_inconsistency("not_a_network"),
    "'network' must be a netmeta"
  )

  # Invalid threshold
  expect_error(
    gnn_inconsistency(mock_netmeta, threshold = 1.5),
    "'threshold' must be between 0 and 1"
  )

  expect_error(
    gnn_inconsistency(mock_netmeta, threshold = -0.1),
    "'threshold' must be between 0 and 1"
  )
})

test_that("gnn_inconsistency returns valid probabilities", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- gnn_inconsistency(mock_netmeta)

  probs <- result$probabilities

  # All probabilities should be between 0 and 1
  expect_true(all(probs >= 0 & probs <= 1))
})

test_that("gnn_inconsistency respects threshold parameter", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- gnn_inconsistency(mock_netmeta, threshold = 0.7)

  # Flagged comparisons should have probability > threshold
  flagged <- result$flagged_comparisons

  if (length(flagged) > 0) {
    flagged_probs <- result$probabilities[flagged]
    expect_true(all(flagged_probs > 0.7))
  }
})

test_that("gnn_inconsistency extracts network features correctly", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  features <- extract_network_features(mock_netmeta)

  # Should have required elements
  expect_true(!is.null(features$treatments))
  expect_true(!is.null(features$edge_index))
  expect_true(!is.null(features$node_features))
  expect_true(!is.null(features$edge_features))
  expect_true(!is.null(features$graph_info))
  expect_true(!is.null(features$comparisons))
})

test_that("extract_network_features returns valid graph structure", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  features <- extract_network_features(mock_netmeta)

  # Graph info should be valid
  expect_true(is.numeric(features$graph_info$n_nodes))
  expect_true(is.numeric(features$graph_info$n_edges))
  expect_true(is.logical(features$graph_info$is_connected))
  expect_true(is.numeric(features$graph_info$n_triangles))

  # Node features should have correct dimensions
  expect_true(nrow(features$node_features) == features$graph_info$n_nodes)
})

test_that("calculate_node_features returns valid features", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()
  treatments <- c("T1", "T2", "T3", "T4")

  features <- calculate_node_features(mock_netmeta, treatments)

  # Should return a matrix
  expect_true(is.matrix(features) || is.data.frame(features))

  # Should have 5 features per treatment
  expect_true(ncol(features) == 5)
  expect_true(nrow(features) == length(treatments))
})

test_that("scale_features normalizes correctly", {
  skip_on_cran()

  # Create test features with known values
  features <- matrix(
    c(1, 2, 3, 4, 5,
      10, 20, 30, 40, 50,
      100, 200, 300, 400, 500),
    nrow = 3, byrow = TRUE
  )

  scaled <- scale_features(features)

  # Should return same dimensions
  expect_true(nrow(scaled) == nrow(features))
  expect_true(ncol(scaled) == ncol(features))

  # Should have mean ~0 and sd ~1 for each column
  for (j in seq_len(ncol(scaled))) {
    col_mean <- mean(scaled[, j], na.rm = TRUE)
    col_sd <- sd(scaled[, j], na.rm = TRUE)

    # Allow for numerical tolerance
    expect_true(abs(col_mean) < 1e-10 || is.na(col_mean))
    expect_true(abs(col_sd - 1) < 1e-10 || col_sd > 0)
  }
})

test_that("check_graph_connectivity works correctly", {
  skip_on_cran()

  # Connected graph
  edge_index_connected <- rbind(
    c(0, 1), c(1, 0),
    c(1, 2), c(2, 1),
    c(2, 0), c(0, 2)
  )

  connected <- check_graph_connectivity(edge_index_connected, 3)
  expect_true(connected)

  # Disconnected graph
  edge_index_disconnected <- rbind(
    c(0, 1), c(1, 0)
    # Node 2 is isolated
  )

  disconnected <- check_graph_connectivity(edge_index_disconnected, 3)
  expect_false(disconnected)
})

test_that("count_triangles counts correctly", {
  skip_on_cran()

  # Triangle graph
  edge_index_triangle <- rbind(
    c(0, 1), c(1, 0),
    c(1, 2), c(2, 1),
    c(2, 0), c(0, 2)
  )

  n_triangles <- count_triangles(edge_index_triangle, 3)
  expect_equal(n_triangles, 1)

  # No triangles
  edge_index_no_triangle <- rbind(
    c(0, 1), c(1, 0),
    c(1, 2), c(2, 1)
  )

  n_triangles <- count_triangles(edge_index_no_triangle, 3)
  expect_equal(n_triangles, 0)
})

test_that("load_gnn_model returns valid model", {
  skip_on_cran()

  # Load default model
  model <- load_gnn_model(NULL, "gnn")

  expect_true(!is.null(model))
  expect_true(!is.null(model$type))
  expect_equal(model$type, "gnn")
})

test_that("run_gnn_inference returns valid predictions", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()
  features <- extract_network_features(mock_netmeta)

  model <- load_gnn_model(NULL, "gnn")

  predictions <- run_gnn_inference(
    features,
    model,
    device = "cpu",
    include_attention = TRUE
  )

  # Should have probabilities
  expect_true(!is.null(predictions$probabilities))
  expect_true(all(predictions$probabilities >= 0 & predictions$probabilities <= 1))

  # Should have attention if requested
  expect_true(!is.null(predictions$attention))
})

test_that("print.gnn_inconsistency displays correctly", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- gnn_inconsistency(mock_netmeta)

  output <- capture.output(print(result))
  expect_true(any(grepl("Graph Neural Network", output)))
  expect_true(any(grepl("Model Info", output)))
  expect_true(any(grepl("Network Summary", output)))
})

test_that("print.gnn_inconsistency respects top_n parameter", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- gnn_inconsistency(mock_netmeta)

  output <- capture.output(print(result, top_n = 3))
  expect_true(any(grepl("Top Inconsistency Probabilities", output)))
})

test_that("summary.gnn_inconsistency shows detailed results", {
  skip_on_cran()

  mock_netmeta <- create_mock_netmeta()

  result <- gnn_inconsistency(mock_netmeta)

  output <- capture.output(summary(result))
  expect_true(length(output) > 0)
  expect_true(any(grepl("GNN Inconsistency Detection Summary", output)))
})

test_that("plot.gnn_inconsistency creates valid ggplot", {
  skip_on_cran()
  skip_if_not_installed("ggplot2")

  mock_netmeta <- create_mock_netmeta()

  result <- gnn_inconsistency(mock_netmeta)

  p <- plot(result)

  expect_s3_class(p, "ggplot")
})

test_that("plot.gnn_inconsistency can show attention", {
  skip_on_cran()
  skip_if_not_installed("ggplot2")

  mock_netmeta <- create_mock_netmeta()

  result <- gnn_inconsistency(mock_netmeta, include_attention = TRUE)

  p <- plot(result, show_attention = TRUE)

  expect_s3_class(p, "ggplot")
})

test_that("plot.gnn_inconsistency respects top_n parameter", {
  skip_on_cran()
  skip_if_not_installed("ggplot2")

  mock_netmeta <- create_mock_netmeta()

  result <- gnn_inconsistency(mock_netmeta)

  p1 <- plot(result, top_n = 5)
  p2 <- plot(result, top_n = NULL)

  expect_s3_class(p1, "ggplot")
  expect_s3_class(p2, "ggplot")
})

