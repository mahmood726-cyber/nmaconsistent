# Helper functions for nmaconsistent package tests
# Provides shared mock data creation functions

#' Create Mock netmeta Object
#'
#' Creates a mock netmeta object for testing purposes.
#' @param n_studies Number of studies (default: 10)
#' @param n_treatments Number of treatments (default: 4)
#' @return A mock netmeta object
#' @keywords internal
create_mock_netmeta <- function(n_studies = 10, n_treatments = 4) {

  treatments <- paste0("T", seq_len(n_treatments))

  # Generate comparisons
  data <- data.frame(
    studlab = paste0("Study_", seq_len(n_studies)),
    treat1 = sample(treatments, n_studies, replace = TRUE),
    treat2 = sample(treatments, n_studies, replace = TRUE),
    TE = rnorm(n_studies, 0, 0.3),
    seTE = runif(n_studies, 0.1, 0.2),
    stringsAsFactors = FALSE
  )

  # Remove self-comparisons
  data <- data[data$treat1 != data$treat2, ]

  if (nrow(data) < n_studies) {
    # Add more studies to reach desired count
    while (nrow(data) < n_studies) {
      pair <- sample(treatments, 2)
      data <- rbind(data, data.frame(
        studlab = paste0("Study_", nrow(data) + 1),
        treat1 = pair[1],
        treat2 = pair[2],
        TE = rnorm(1, 0, 0.3),
        seTE = runif(1, 0.1, 0.2),
        stringsAsFactors = FALSE
      ))
    }
  }

  # Create TE matrix
  n_eff <- min(n_treatments, 3)
  TE_fixed <- matrix(0, nrow = n_eff, ncol = n_eff)
  for (i in 1:(n_eff - 1)) {
    for (j in (i + 1):n_eff) {
      TE_fixed[i, j] <- rnorm(1, 0, 0.2)
      TE_fixed[j, i] <- -TE_fixed[i, j]
    }
  }
  rownames(TE_fixed) <- colnames(TE_fixed) <- treatments[1:n_eff]

  # Create seTE matrix
  seTE_fixed <- matrix(0.1, nrow = n_eff, ncol = n_eff)
  diag(seTE_fixed) <- 0
  rownames(seTE_fixed) <- colnames(seTE_fixed) <- treatments[1:n_eff]

  structure(
    list(
      studlab = data$studlab,
      treat1 = data$treat1,
      treat2 = data$treat2,
      TE = data$TE,
      seTE = data$seTE,
      sm = "MD",
      n = rep(100, nrow(data)),
      event1 = rbinom(nrow(data), 100, 0.3),
      n1 = rep(100, nrow(data)),
      event2 = rbinom(nrow(data), 100, 0.25),
      n2 = rep(100, nrow(data)),
      Q = sum((data$TE / data$seTE)^2),
      df = nrow(data) - n_eff,
      Q.inconsistency = 2.5,
      df.inconsistency = max(1, n_eff - 2),
      TE.fixed = TE_fixed,
      seTE.fixed = seTE_fixed,
      TE.random = TE_fixed,
      seTE.random = seTE_fixed,
      reference.group = treatments[1],
      sep.trts = ":",
      nchar.trts = 100
    ),
    class = "netmeta"
  )
}

#' Create Mock Network Data
#'
#' Creates mock network meta-analysis data for testing.
#' @return A data frame with network data
#' @keywords internal
create_mock_network_data <- function() {
  n_studies <- 10
  treatments <- paste0("T", 1:4)

  data.frame(
    studlab = paste0("Study_", seq_len(n_studies)),
    treat1 = sample(treatments, n_studies, replace = TRUE),
    treat2 = sample(treatments, n_studies, replace = TRUE),
    TE = rnorm(n_studies, 0, 0.3),
    seTE = runif(n_studies, 0.1, 0.2),
    event1 = rbinom(n_studies, 100, 0.3),
    n1 = rep(100, n_studies),
    event2 = rbinom(n_studies, 100, 0.25),
    n2 = rep(100, n_studies),
    stringsAsFactors = FALSE
  )
}

#' Create Mock Network with Known Inconsistency
#'
#' Creates a network with known inconsistency for testing detection.
#' @return A mock netmeta object with inconsistency
#' @keywords internal
create_mock_netmeta_with_inconsistency <- function() {
  n_studies <- 12
  treatments <- c("T1", "T2", "T3")

  # Create inconsistent loop: T1-T2-T3
  # T1-T2: positive, T2-T3: positive, T3-T1: should be negative but make positive
  data <- data.frame(
    studlab = paste0("Study_", seq_len(n_studies)),
    treat1 = c(rep("T1", 4), rep("T2", 4), rep("T3", 4)),
    treat2 = c(rep("T2", 4), rep("T3", 4), rep("T1", 4)),
    TE = c(rnorm(4, 0.5, 0.05),
           rnorm(4, 0.3, 0.05),
           rnorm(4, 0.6, 0.05)),  # Inconsistent! Should be ~-0.8
    seTE = runif(n_studies, 0.08, 0.12),
    stringsAsFactors = FALSE
  )

  TE_fixed <- matrix(c(
    0, 0.5, 0.5,
    -0.5, 0, 0.3,
    -0.5, -0.3, 0
  ), nrow = 3, byrow = TRUE)

  rownames(TE_fixed) <- colnames(TE_fixed) <- treatments

  seTE_fixed <- matrix(0.1, nrow = 3, ncol = 3)
  diag(seTE_fixed) <- 0
  rownames(seTE_fixed) <- colnames(seTE_fixed) <- treatments

  structure(
    list(
      studlab = data$studlab,
      treat1 = data$treat1,
      treat2 = data$treat2,
      TE = data$TE,
      seTE = data$seTE,
      sm = "MD",
      n = rep(100, n_studies),
      Q = 25.5,
      df = 9,
      Q.inconsistency = 12.5,
      df.inconsistency = 1,
      TE.fixed = TE_fixed,
      seTE.fixed = seTE_fixed,
      reference.group = "T1"
    ),
    class = "netmeta"
  )
}

#' Create Mock Consistent Network
#'
#' Creates a network without inconsistency for testing.
#' @return A mock netmeta object without inconsistency
#' @keywords internal
create_mock_netmeta_consistent <- function() {
  n_studies <- 12
  treatments <- c("T1", "T2", "T3")

  # Create consistent loop
  data <- data.frame(
    studlab = paste0("Study_", seq_len(n_studies)),
    treat1 = c(rep("T1", 4), rep("T2", 4), rep("T3", 4)),
    treat2 = c(rep("T2", 4), rep("T3", 4), rep("T1", 4)),
    TE = c(rnorm(4, 0.3, 0.03),
           rnorm(4, 0.2, 0.03),
           rnorm(4, -0.5, 0.03)),  # Consistent: ~-(0.3 + 0.2)
    seTE = runif(n_studies, 0.08, 0.12),
    stringsAsFactors = FALSE
  )

  TE_fixed <- matrix(c(
    0, 0.3, 0.3,
    -0.3, 0, 0.2,
    -0.3, -0.2, 0
  ), nrow = 3, byrow = TRUE)

  rownames(TE_fixed) <- colnames(TE_fixed) <- treatments

  seTE_fixed <- matrix(0.1, nrow = 3, ncol = 3)
  diag(seTE_fixed) <- 0
  rownames(seTE_fixed) <- colnames(seTE_fixed) <- treatments

  structure(
    list(
      studlab = data$studlab,
      treat1 = data$treat1,
      treat2 = data$treat2,
      TE = data$TE,
      seTE = data$seTE,
      sm = "MD",
      n = rep(100, n_studies),
      Q = 2.5,
      df = 9,
      Q.inconsistency = 0.5,
      df.inconsistency = 1,
      TE.fixed = TE_fixed,
      seTE.fixed = seTE_fixed,
      reference.group = "T1"
    ),
    class = "netmeta"
  )
}

#' Create Mock Star Network
#'
#' Creates a star network with no loops.
#' @return A mock netmeta object (star topology)
#' @keywords internal
create_mock_netmeta_star <- function() {
  n_studies <- 5
  treatments <- paste0("T", 1:6)

  data <- data.frame(
    studlab = paste0("Study_", seq_len(n_studies)),
    treat1 = rep("T1", n_studies),
    treat2 = treatments[2:(n_studies + 1)],
    TE = rnorm(n_studies, 0, 0.3),
    seTE = runif(n_studies, 0.1, 0.2),
    stringsAsFactors = FALSE
  )

  structure(
    list(
      studlab = data$studlab,
      treat1 = data$treat1,
      treat2 = data$treat2,
      TE = data$TE,
      seTE = data$seTE,
      sm = "MD",
      n = rep(100, n_studies),
      Q = sum((data$TE / data$seTE)^2),
      df = 4,
      Q.inconsistency = 0.1,
      df.inconsistency = 0,
      reference.group = "T1"
    ),
    class = "netmeta"
  )
}

#' Create Mock Sparse Network
#'
#' Creates a sparse network with minimal connections.
#' @return A mock netmeta object (sparse topology)
#' @keywords internal
create_mock_netmeta_sparse <- function() {
  n_studies <- 5
  treatments <- c("T1", "T2", "T3", "T4")

  data <- data.frame(
    studlab = paste0("Study_", seq_len(n_studies)),
    treat1 = c("T1", "T1", "T2", "T2", "T3"),
    treat2 = c("T2", "T3", "T3", "T4", "T4"),
    TE = rnorm(n_studies, 0, 0.3),
    seTE = runif(n_studies, 0.1, 0.2),
    stringsAsFactors = FALSE
  )

  structure(
    list(
      studlab = data$studlab,
      treat1 = data$treat1,
      treat2 = data$treat2,
      TE = data$TE,
      seTE = data$seTE,
      sm = "MD",
      n = rep(50, n_studies),
      Q = sum((data$TE / data$seTE)^2),
      df = 3,
      Q.inconsistency = 0.5,
      df.inconsistency = 1,
      reference.group = "T1"
    ),
    class = "netmeta"
  )
}

#' Create Mock Stanfit Object
#'
#' Creates a mock stanfit object for testing Bayesian methods.
#' @param n_samples Number of posterior samples
#' @param n_treatments Number of treatments
#' @return A mock stanfit object
#' @keywords internal
create_mock_stanfit <- function(n_samples = 100, n_treatments = 4) {

  # Simulate treatment effects
  d <- matrix(rnorm(n_samples * (n_treatments - 1), 0, 0.3),
              nrow = n_samples)
  colnames(d) <- paste0("d.", paste0("T", 2:n_treatments))

  # Sigma (residual SD)
  sigma <- rnorm(n_samples, 0.2, 0.05)

  # Create posterior list
  posterior <- list(
    d = d,
    sigma = sigma
  )

  # Create mock stanfit object
  structure(
    list(
      posterior = posterior,
      model_name = "nma_inconsistency",
      pars = c("d", "sigma"),
      n_samples = n_samples,
      chains = 4,
      iter = 2000,
      warmup = 1000
    ),
    class = c("stanfit", "mock_stanfit")
  )
}

#' Create Mock nma_network Object
#'
#' Creates a mock nma_network object for testing.
#' @param n_treatments Number of treatments
#' @return A mock nma_network object
#' @keywords internal
create_mock_nma_network <- function(n_treatments = 4) {

  treatments <- paste0("T", seq_len(n_treatments))

  structure(
    list(
      treatments = treatments,
      n_treatments = n_treatments,
      reference = "T1",
      n_studies = 10,
      likelihood = "binomial",
      link = "logit"
    ),
    class = c("nma_network", "mock_nma_network")
  )
}

#' Create Mock Network with NA Values
#'
#' Creates a network with some NA values for robustness testing.
#' @return A mock netmeta object with NAs
#' @keywords internal
create_mock_netmeta_with_na <- function() {
  mock_netmeta <- create_mock_netmeta()

  # Add some NA values
  mock_netmeta$TE[c(3, 7)] <- NA
  mock_netmeta$seTE[c(3, 7)] <- NA

  mock_netmeta
}

#' Generate Mock Topology Edges
#'
#' Generates edge lists for different network topologies.
#' @param topology Type of topology
#' @param n_treatments Number of treatments
#' @return List of edges
#' @keywords internal
generate_mock_topology_edges <- function(topology, n_treatments) {

  treatments <- paste0("T", seq_len(n_treatments))

  edges <- switch(topology,
    "dense" = {
      # All pairwise connections
      edges <- list()
      idx <- 0
      for (i in 1:(n_treatments - 1)) {
        for (j in (i + 1):n_treatments) {
          idx <- idx + 1
          edges[[idx]] <- c(treatments[i], treatments[j])
        }
      }
      edges
    },
    "sparse" = {
      # Linear chain
      edges <- list()
      for (i in 1:(n_treatments - 1)) {
        edges[[i]] <- c(treatments[i], treatments[i + 1])
      }
      edges
    },
    "star" = {
      # Star with T1 at center
      edges <- list()
      for (i in 2:n_treatments) {
        edges[[i - 1]] <- c(treatments[1], treatments[i])
      }
      edges
    },
    "loop" = {
      # Circular loop
      edges <- list()
      for (i in 1:n_treatments) {
        j <- ifelse(i == n_treatments, 1, i + 1)
        edges[[i]] <- c(treatments[i], treatments[j])
      }
      edges
    },
    # Default: sparse
    generate_mock_topology_edges("sparse", n_treatments)
  )

  return(edges)
}

#' Compare Inconsistency Methods
#'
#' Test helper function to compare multiple methods.
#' @param datasets List of datasets
#' @param methods Methods to compare
#' @param metrics Metrics to calculate
#' @return Comparison results
#' @keywords internal
compare_inconsistency_methods <- function(datasets, methods, metrics) {

  results <- list()

  for (dataset_name in names(datasets)) {
    dataset_results <- list()

    for (method in methods) {
      result <- tryCatch({
        switch(method,
          "kl_divergence" = kl_inconsistency(datasets[[dataset_name]]),
          "local_global_hybrid" = local_global_hybrid(datasets[[dataset_name]]),
          "bootstrap" = bootstrap_inconsistency(datasets[[dataset_name]], B = 30),
          "contrast_based" = contrast_inconsistency(datasets[[dataset_name]]),
          "gnn" = gnn_inconsistency(datasets[[dataset_name]]),
          NULL
        )
      }, error = function(e) {
        list(error = e$message)
      })

      dataset_results[[method]] <- result
    }

    results[[dataset_name]] <- dataset_results
  }

  return(results)
}


#' Create Mock Multi-Arm Network
#'
#' Creates a mock netmeta object with known multi-arm study structure
#' for testing multi-arm support in inconsistency detection methods.
#'
#' @param n_studies_per_arm Number of studies per arm configuration
#' @param max_arms Maximum number of arms in multi-arm studies
#'
#' @return A mock netmeta object with multi-arm studies
#' @keywords internal
create_mock_netmeta_multiarm <- function(n_studies_per_arm = 2, max_arms = 4) {

  treatments <- paste0("T", 1:max_arms)

  # Create multi-arm studies (3-arm and 4-arm studies)
  data_list <- list()

  # 3-arm studies: T1-T2, T1-T3, T2-T3
  for (i in 1:n_studies_per_arm) {
    study_id <- paste0("Multi3_", i)
    data_list[[length(data_list) + 1]] <- data.frame(
      studlab = rep(study_id, 3),
      treat1 = c("T1", "T1", "T2"),
      treat2 = c("T2", "T3", "T3"),
      TE = rnorm(3, 0.3, 0.05),
      seTE = runif(3, 0.08, 0.12),
      stringsAsFactors = FALSE
    )
  }

  # 4-arm studies: T1-T2, T1-T3, T1-T4, T2-T3, T2-T4, T3-T4
  for (i in 1:n_studies_per_arm) {
    study_id <- paste0("Multi4_", i)
    data_list[[length(data_list) + 1]] <- data.frame(
      studlab = rep(study_id, 6),
      treat1 = c("T1", "T1", "T1", "T2", "T2", "T3"),
      treat2 = c("T2", "T3", "T4", "T3", "T4", "T4"),
      TE = rnorm(6, 0.2, 0.05),
      seTE = runif(6, 0.08, 0.12),
      stringsAsFactors = FALSE
    )
  }

  # Some 2-arm studies for comparison
  for (i in 1:(n_studies_per_arm * 2)) {
    study_id <- paste0("TwoArm_", i)
    pair <- sample(treatments[1:4], 2)
    data_list[[length(data_list) + 1]] <- data.frame(
      studlab = study_id,
      treat1 = pair[1],
      treat2 = pair[2],
      TE = rnorm(1, 0, 0.3),
      seTE = runif(1, 0.08, 0.12),
      stringsAsFactors = FALSE
    )
  }

  # Combine all data
  data <- do.call(rbind, data_list)

  # Create TE matrix
  n_eff <- 4
  TE_fixed <- matrix(0, nrow = n_eff, ncol = n_eff)
  for (i in 1:(n_eff - 1)) {
    for (j in (i + 1):n_eff) {
      TE_fixed[i, j] <- rnorm(1, 0, 0.2)
      TE_fixed[j, i] <- -TE_fixed[i, j]
    }
  }
  rownames(TE_fixed) <- colnames(TE_fixed) <- treatments[1:n_eff]

  # Create seTE matrix
  seTE_fixed <- matrix(0.1, nrow = n_eff, ncol = n_eff)
  diag(seTE_fixed) <- 0
  rownames(seTE_fixed) <- colnames(seTE_fixed) <- treatments[1:n_eff]

  structure(
    list(
      studlab = data$studlab,
      treat1 = data$treat1,
      treat2 = data$treat2,
      TE = data$TE,
      seTE = data$seTE,
      sm = "MD",
      n = rep(100, nrow(data)),
      event1 = rbinom(nrow(data), 100, 0.3),
      n1 = rep(100, nrow(data)),
      event2 = rbinom(nrow(data), 100, 0.25),
      n2 = rep(100, nrow(data)),
      Q = sum((data$TE / data$seTE)^2),
      df = nrow(data) - n_eff,
      Q.inconsistency = 3.5,
      df.inconsistency = max(1, n_eff - 2),
      TE.fixed = TE_fixed,
      seTE.fixed = seTE_fixed,
      TE.random = TE_fixed,
      seTE.random = seTE_fixed,
      reference.group = treatments[1],
      sep.trts = ":",
      nchar.trts = 100,
      # Add tau.square for multi-arm covariance calculation
      tau.square = 0.05
    ),
    class = "netmeta"
  )
}


#' Verify Multi-Arm Structure is Preserved
#'
#' Helper function to verify that a method properly preserves multi-arm
#' study structure. Returns information about multi-arm handling.
#'
#' @param network A netmeta object (original or processed)
#'
#' @return List with multi-arm structure information
#' @keywords internal
verify_multi_arm_structure <- function(network) {

  # Count comparisons per study
  study_counts <- table(network$studlab)

  # Multi-arm studies have >1 comparisons
  multi_arm_studies <- names(study_counts[study_counts > 1])

  # Get details for each multi-arm study
  multi_arm_details <- lapply(multi_arm_studies, function(study_id) {
    study_idx <- which(network$studlab == study_id)

    # Get unique treatments in this study
    treatments <- unique(c(network$treat1[study_idx], network$treat2[study_idx]))

    list(
      study_id = study_id,
      n_comparisons = length(study_idx),
      n_arms = length(treatments),
      treatments = treatments
    )
  })

  return(list(
    n_studies = length(unique(network$studlab)),
    n_multi_arm_studies = length(multi_arm_studies),
    multi_arm_study_names = multi_arm_studies,
    multi_arm_details = multi_arm_details
  ))
}


#' Test Multi-Arm Covariance Calculation
#'
#' Unit test helper to verify that covariance matrices correctly account
#' for multi-arm study structure.
#'
#' @param network A netmeta object with multi-arm studies
#'
#' @return Test results
#' @keywords internal
test_multi_arm_covariance <- function(network) {

  multi_arm_info <- verify_multi_arm_structure(network)

  if (multi_arm_info$n_multi_arm_studies == 0) {
    return(list(
      passed = TRUE,
      message = "No multi-arm studies to test",
      details = multi_arm_info
    ))
  }

  # Test each multi-arm study
  test_results <- lapply(multi_arm_info$multi_arm_details, function(study) {
    study_id <- study$study_id

    # Get covariance for this study using contrast_inconsistency function
    # (if available)
    tryCatch({
      Sigma <- build_nma_covariance_matrix(network)

      # Check properties
      is_square <- nrow(Sigma) == ncol(Sigma)
      is_symmetric <- all(Sigma == t(Sigma))
      positive_diag <- all(diag(Sigma) > 0)

      # Check that off-diagonal elements exist for multi-arm studies
      study_idx <- which(network$studlab == study_id)
      has_covariance <- FALSE

      if (length(study_idx) > 1) {
        # Check if any off-diagonal elements are non-zero
        off_diag <- Sigma[study_idx, study_idx]
        diag(off_diag) <- 0
        has_covariance <- any(off_diag != 0)
      }

      list(
        study_id = study_id,
        passed = is_square && is_symmetric && positive_diag && has_covariance,
        is_square = is_square,
        is_symmetric = is_symmetric,
        positive_diag = positive_diag,
        has_covariance = has_covariance
      )
    }, error = function(e) {
      list(
        study_id = study_id,
        passed = FALSE,
        error = e$message
      )
    })
  })

  all_passed <- all(sapply(test_results, function(x) x$passed))

  return(list(
    passed = all_passed,
    n_tests = length(test_results),
    test_results = test_results,
    multi_arm_info = multi_arm_info
  ))
}
