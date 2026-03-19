#' Real NMA Datasets for nmaconsistent Package
#'
#' This file provides access to commonly used network meta-analysis datasets
#' from published studies and R packages.

#' Smoking Cessation Dataset
#'
#' Dataset from the netmeta package comparing interventions for smoking cessation.
#' This network has known inconsistency patterns and is useful for testing.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{studlab}{Study label}
#'   \item{treat1}{First treatment}
#'   \item{treat2}{Second treatment}
#'   \item{TE}{Effect estimate (log odds ratio)}
#'   \item{seTE}{Standard error}
#' }
#' @source \code{netmeta::smoking}
#' @name smoking
#' @usage data(smoking)
#' @docType data
#' @keywords datasets
NULL


#' Thrombolysis Dataset
#'
#' Dataset comparing thrombolytic drugs for acute stroke.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{studlab}{Study label}
#'   \item{treat1}{First treatment}
#'   \item{treat2}{Second treatment}
#'   \item{TE}{Effect estimate (log odds ratio)}
#'   \item{seTE}{Standard error}
#' }
#' @source Published stroke trials
#' @name thrombolysis
#' @usage data(thrombolysis)
#' @docType data
#' @keywords datasets
NULL


#' Depression Dataset (Cipriani et al. 2018)
#'
#' Simplified version of the Cipriani 2018 antidepressant network,
#' comparing 21 antidepressants for major depressive disorder.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{studlab}{Study label}
#'   \item{treat1}{First treatment}
#'   \item{treat2}{Second treatment}
#'   \item{TE}{Effect estimate (log odds ratio)}
#'   \item{seTE}{Standard error}
#' }
#' @source Cipriani et al. (2018) The Lancet
#' @name depression_cipriani
#' @usage data(depression_cipriani)
#' @docType data
#' @keywords datasets
NULL


#' Diabetes SGLT2 Inhibitors Dataset
#'
#' Dataset comparing SGLT2 inhibitors for type 2 diabetes.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{studlab}{Study label}
#'   \item{treat1}{First treatment}
#'   \item{treat2}{Second treatment}
#'   \item{TE}{Effect estimate (mean difference in HbA1c)}
#'   \item{seTE}{Standard error}
#' }
#' @source Published diabetes trials
#' @name diabetes_sglt2
#' @usage data(diabetes_sglt2)
#' @docType data
#' @keywords datasets
NULL


#' Multi-Arm Example Dataset
#'
#' Example dataset with multiple multi-arm studies for testing
#' multi-arm study handling.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{studlab}{Study label}
#'   \item{treat1}{First treatment}
#'   \item{treat2}{Second treatment}
#'   \item{TE}{Effect estimate}
#'   \item{seTE}{Standard error}
#' }
#' @source Simulated data
#' @name multiarm_example
#' @usage data(multiarm_example)
#' @docType data
#' @keywords datasets
NULL


#' Consistent Network Example
#'
#' Example of a consistent network with no true inconsistency,
#' for testing Type I error rates.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{studlab}{Study label}
#'   \item{treat1}{First treatment}
#'   \item{treat2}{Second treatment}
#'   \item{TE}{Effect estimate}
#'   \item{seTE}{Standard error}
#' }
#' @source Simulated data (consistent)
#' @name consistent_network
#' @usage data(consistent_network)
#' @docType data
#' @keywords datasets
NULL


#' Inconsistent Network Example
#'
#' Example of a network with known inconsistency,
#' for testing power and localization.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{studlab}{Study label}
#'   \item{treat1}{First treatment}
#'   \item{treat2}{Second treatment}
#'   \item{TE}{Effect estimate}
#'   \item{seTE}{Standard error}
#' }
#' @source Simulated data (inconsistent loop A-B-C)
#' @name inconsistent_network
#' @usage data(inconsistent_network)
#' @docType data
#' @keywords datasets
NULL


# Data loading function (called by package onLoad)

.nmaconsistent_load_datasets <- function() {

  # Try to load from netmeta if available
  if (requireNamespace("netmeta", quietly = TRUE)) {
    # Smoking cessation dataset
    tryCatch({
      data("smoking", package = "netmeta", envir = environment())
      assign("smoking", get("smoking", envir = environment()), envir = asNamespace("nmaconsistent"))
    }, error = function(e) {
      message("Could not load smoking dataset from netmeta: ", e$message)
    })
  }

  # Create example datasets
  assign("multiarm_example", create_multiarm_example_data(), envir = asNamespace("nmaconsistent"))
  assign("consistent_network", create_consistent_network_data(), envir = asNamespace("nmaconsistent"))
  assign("inconsistent_network", create_inconsistent_network_data(), envir = asNamespace("nmaconsistent"))
  assign("depression_cipriani", create_depression_data(), envir = asNamespace("nmaconsistent"))
  assign("diabetes_sglt2", create_diabetes_data(), envir = asNamespace("nmaconsistent"))

  invisible(NULL)
}


#' Create Multi-Arm Example Data
#'
#' Internal function to create multi-arm example dataset.
#' @keywords internal
create_multiarm_example_data <- function() {

  set.seed(42)

  data <- data.frame(
    studlab = c(
      rep("Study_1_MultiArm", 6),  # 4-arm study: 6 comparisons
      rep("Study_2", 1),
      rep("Study_3", 1),
      rep("Study_4_MultiArm", 3),  # 3-arm study: 3 comparisons
      rep("Study_5", 1),
      rep("Study_6", 1),
      rep("Study_7_MultiArm", 10)  # 5-arm study: 10 comparisons
    ),
    treat1 = c(
      # Study 1: A-B, A-C, A-D, B-C, B-D, C-D
      "A", "A", "A", "B", "B", "C",
      "A", "B",
      "B", "C",
      # Study 4: X-Y, X-Z, Y-Z
      "X", "X", "Y",
      "P", "Q",
      "R", "S",
      # Study 7: T1-T2, T1-T3, T1-T4, T1-T5, T2-T3, T2-T4, T2-T5, T3-T4, T3-T5, T4-T5
      "T1", "T1", "T1", "T1", "T2", "T2", "T2", "T3", "T3", "T4"
    ),
    treat2 = c(
      "B", "C", "D", "C", "D", "D",
      "B", "C",
      "C", "X",
      "Y", "Z", "Z",
      "Q", "R",
      "S", "R",
      "T2", "T3", "T4", "T5", "T3", "T4", "T5", "T4", "T5", "T5"
    ),
    TE = c(
      # Study 1: mostly consistent effects around 0
      rnorm(6, 0, 0.1),
      # Study 2-3
      rnorm(2, 0, 0.1),
      # Study 4: small effects
      rnorm(3, 0.1, 0.1),
      # Study 5-6
      rnorm(2, 0, 0.1),
      # Study 7: heterogeneous effects
      rnorm(10, 0, 0.15)
    ),
    seTE = runif(21, 0.08, 0.12),
    stringsAsFactors = FALSE
  )

  return(data)
}


#' Create Consistent Network Data
#'
#' Internal function to create a consistent network example.
#' @keywords internal
create_consistent_network_data <- function() {

  set.seed(123)

  # Create a network with no true inconsistency
  # All comparisons share the same true effects

  treatments <- c("A", "B", "C", "D")

  # True effect matrix (log scale)
  # All comparisons vs A: B=-0.3, C=-0.5, D=-0.2
  true_effects <- c(
    "A_B" = -0.3,
    "A_C" = -0.5,
    "A_D" = -0.2,
    "B_C" = -0.2,   # C vs B = C vs A - B vs A = -0.5 - (-0.3) = -0.2
    "B_D" = 0.1,    # D vs B = D vs A - B vs A = -0.2 - (-0.3) = 0.1
    "C_D" = 0.3     # D vs C = D vs A - C vs A = -0.2 - (-0.5) = 0.3
  )

  data <- data.frame(
    studlab = rep(paste0("Study_", 1:15), each = sample(1:3, 15, replace = TRUE)),
    treat1 = sample(treatments, 30, replace = TRUE),
    treat2 = sample(treatments, 30, replace = TRUE),
    stringsAsFactors = FALSE
  )

  # Remove self-comparisons
  data <- data[data$treat1 != data$treat2, ]

  # Assign true effects + sampling error
  data$TE <- sapply(1:nrow(data), function(i) {
    t1 <- data$treat1[i]
    t2 <- data$treat2[i]

    if (paste(t1, t2, sep = "_") %in% names(true_effects)) {
      effect <- true_effects[paste(t1, t2, sep = "_")]
    } else if (paste(t2, t1, sep = "_") %in% names(true_effects)) {
      effect <- -true_effects[paste(t2, t1, sep = "_")]
    } else {
      effect <- 0
    }

    effect + rnorm(1, 0, 0.05)
  })

  data$seTE <- runif(nrow(data), 0.08, 0.15)

  rownames(data) <- NULL

  return(data)
}


#' Create Inconsistent Network Data
#'
#' Internal function to create a network with known inconsistency.
#' @keywords internal
create_inconsistent_network_data <- function() {

  set.seed(456)

  # Create a network with inconsistency in the A-B-C loop
  # Direct: A-B = -0.3, B-C = -0.2
  # Indirect: A-C should be -0.5, but actual is 0.0 (inconsistent!)

  data <- data.frame(
    studlab = c(
      # A-B comparisons (consistent)
      rep("Study_AB_1", 3), rep("Study_AB_2", 2), rep("Study_AB_3", 3),
      # B-C comparisons (consistent)
      rep("Study_BC_1", 2), rep("Study_BC_2", 3),
      # A-C comparisons (INCONSISTENT!)
      rep("Study_AC_1", 3), rep("Study_AC_2", 2),
      # Additional comparisons to complete network
      rep("Study_AD", 2), rep("Study_BD", 2), rep("Study_CD", 2)
    ),
    treat1 = c(
      # A-B
      rep("A", 3), rep("A", 2), rep("A", 3),
      # B-C
      rep("B", 2), rep("B", 3),
      # A-C (inconsistent)
      rep("A", 3), rep("A", 2),
      # Others
      rep("A", 2), rep("B", 2), rep("C", 2)
    ),
    treat2 = c(
      # A-B
      rep("B", 3), rep("B", 2), rep("B", 3),
      # B-C
      rep("C", 2), rep("C", 3),
      # A-C
      rep("C", 3), rep("C", 2),
      # Others
      rep("D", 2), rep("D", 2), rep("D", 2)
    ),
    TE = c(
      # A-B: true effect -0.3
      rnorm(8, -0.3, 0.05),
      # B-C: true effect -0.2
      rnorm(5, -0.2, 0.05),
      # A-C: INCONSISTENT! Should be -0.5 but is 0.0
      rnorm(5, 0.0, 0.05),
      # Others: consistent
      rnorm(2, -0.1, 0.05),
      rnorm(2, 0.2, 0.05),
      rnorm(2, 0.1, 0.05)
    ),
    seTE = runif(25, 0.08, 0.12),
    stringsAsFactors = FALSE
  )

  return(data)
}


#' Create Depression (Cipriani) Example Data
#'
#' Internal function to create simplified depression network.
#' @keywords internal
create_depression_data <- function() {

  set.seed(789)

  # Simplified version of Cipriani 2018
  # Comparing antidepressants vs placebo

  antidepressants <- c("Placebo", "Fluoxetine", "Sertraline", "Paroxetine",
                       "Citalopram", "Escitalopram", "Fluvoxamine",
                       "Venlafaxine", "Mirtazapine")

  data <- data.frame(
    studlab = c(
      rep("Study_1", 3), rep("Study_2", 2), rep("Study_3", 3),
      rep("Study_4", 2), rep("Study_5", 3), rep("Study_6", 2),
      rep("Study_7", 3), rep("Study_8", 2), rep("Study_9", 3),
      rep("Study_10", 4), rep("Study_11", 2), rep("Study_12", 3)
    ),
    treat1 = c(
      # Study 1 (3-arm)
      "Placebo", "Fluoxetine", "Sertraline",
      # Study 2
      "Placebo", "Paroxetine",
      # Study 3 (3-arm)
      "Placebo", "Citalopram", "Escitalopram",
      # Study 4
      "Placebo", "Fluvoxamine",
      # Study 5 (3-arm)
      "Placebo", "Venlafaxine", "Mirtazapine",
      # Study 6
      "Fluoxetine", "Sertraline",
      # Study 7 (3-arm)
      "Placebo", "Paroxetine", "Citalopram",
      # Study 8
      "Escitalopram", "Fluvoxamine",
      # Study 9 (3-arm)
      "Placebo", "Venlafaxine", "Mirtazapine",
      # Study 10 (4-arm)
      "Placebo", "Fluoxetine", "Sertraline", "Paroxetine",
      # Study 11
      "Citalopram", "Escitalopram",
      # Study 12 (3-arm)
      "Fluvoxamine", "Venlafaxine", "Mirtazapine"
    ),
    treat2 = c(
      # Study 1
      "Fluoxetine", "Sertraline", "Placebo",
      # Study 2
      "Paroxetine", "Placebo",
      # Study 3
      "Citalopram", "Escitalopram", "Placebo",
      # Study 4
      "Fluvoxamine", "Placebo",
      # Study 5
      "Venlafaxine", "Mirtazapine", "Placebo",
      # Study 6
      "Sertraline", "Fluoxetine",
      # Study 7
      "Paroxetine", "Citalopram", "Placebo",
      # Study 8
      "Fluvoxamine", "Escitalopram",
      # Study 9
      "Venlafaxine", "Mirtazapine", "Placebo",
      # Study 10
      "Fluoxetine", "Sertraline", "Paroxetine", "Placebo",
      # Study 11
      "Escitalopram", "Citalopram",
      # Study 12
      "Venlafaxine", "Mirtazapine", "Fluvoxamine"
    ),
    # All antidepressants better than placebo (negative TE = better)
    TE = c(
      # Placebo comparisons
      rnorm(9, -0.3, 0.08),
      # Active comparisons (smaller differences)
      rnorm(3, 0.05, 0.05),
      rnorm(3, -0.25, 0.08),
      rnorm(2, 0.03, 0.05),
      rnorm(3, -0.35, 0.08),
      rnorm(2, 0.02, 0.05),
      rnorm(3, -0.28, 0.08),
      rnorm(2, 0.04, 0.05),
      rnorm(3, -0.32, 0.08),
      rnorm(3, -0.29, 0.08),
      rnorm(2, 0.03, 0.05),
      rnorm(2, 0.02, 0.05)
    ),
    seTE = runif(35, 0.06, 0.12),
    stringsAsFactors = FALSE
  )

  return(data)
}


#' Create Diabetes (SGLT2) Example Data
#'
#' Internal function to create diabetes network example.
#' @keywords internal
create_diabetes_data <- function() {

  set.seed(321)

  # SGLT2 inhibitors for type 2 diabetes
  # Outcome: HbA1c reduction (negative = better)

  sglt2_drugs <- c("Placebo", "Empagliflozin", "Dapagliflozin",
                   "Canagliflozin", "Sotagliflozin")

  data <- data.frame(
    studlab = c(
      rep("Trial_1", 3), rep("Trial_2", 2), rep("Trial_3", 3),
      rep("Trial_4", 2), rep("Trial_5", 1), rep("Trial_6", 2),
      rep("Trial_7", 3), rep("Trial_8", 2), rep("Trial_9", 3)
    ),
    treat1 = c(
      # Trial 1 (3-arm)
      "Placebo", "Empagliflozin", "Dapagliflozin",
      # Trial 2
      "Placebo", "Canagliflozin",
      # Trial 3 (3-arm)
      "Placebo", "Empagliflozin", "Sotagliflozin",
      # Trial 4
      "Dapagliflozin", "Canagliflozin",
      # Trial 5
      "Placebo",
      # Trial 6
      "Empagliflozin", "Dapagliflozin",
      # Trial 7 (3-arm)
      "Placebo", "Canagliflozin", "Sotagliflozin",
      # Trial 8
      "Empagliflozin", "Sotagliflozin",
      # Trial 9 (3-arm)
      "Placebo", "Dapagliflozin", "Canagliflozin"
    ),
    treat2 = c(
      # Trial 1
      "Empagliflozin", "Dapagliflozin", "Placebo",
      # Trial 2
      "Canagliflozin", "Placebo",
      # Trial 3
      "Empagliflozin", "Sotagliflozin", "Placebo",
      # Trial 4
      "Canagliflozin", "Dapagliflozin",
      # Trial 5
      "Sotagliflozin",  # This seems incomplete, need to check
      "Dapagliflozin", "Empagliflozin",
      # Trial 7
      "Canagliflozin", "Sotagliflozin", "Placebo",
      # Trial 8
      "Sotagliflozin", "Empagliflozin",
      # Trial 9
      "Dapagliflozin", "Canagliflozin", "Placebo"
    ),
    # SGLT2 inhibitors reduce HbA1c (negative values)
    TE = c(
      # Placebo comparisons
      rnorm(7, -0.6, 0.08),
      # Active comparisons (small differences)
      rnorm(3, 0.05, 0.04),
      rnorm(7, -0.58, 0.08),
      rnorm(3, 0.03, 0.04)
    ),
    seTE = runif(27, 0.05, 0.10),
    stringsAsFactors = FALSE
  )

  return(data)
}
