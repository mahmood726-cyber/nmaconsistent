#!/usr/bin/env rscript
# TEMPLATE: Inconsistency Analysis with nmaconsistent
# Modify the marked sections to use with your data
#
# Usage:
#   1. Copy this file to your working directory
#   2. Modify the CONFIGURATION section below
#   3. Run: source("analysis_template.R")

# =============================================================================
# CONFIGURATION
# =============================================================================

# YOUR DATA FILE
# Modify: Point to your CSV file with NMA data
# Expected columns: studlab, treat1, treat2, TE, seTE
DATA_FILE <- "path/to/your/data.csv"

# ANALYSIS PURPOSE
# Options: "exploratory", "confirmatory", "validation"
PURPOSE <- "confirmatory"

# OUTPUT DIRECTORY
# Where to save results
OUTPUT_DIR <- "outputs"

# METHODS TO RUN
# Options: "all" or specific methods: "kl", "hybrid", "bootstrap", "contrast"
METHODS <- "all"

# EFFECT MEASURE
# Options: "OR" (odds ratio), "RR" (risk ratio), "MD" (mean difference),
#          "SMD" (standardized mean difference)
EFFECT_MEASURE <- "OR"

# BOOTSTRAP REPLICATIONS
# Number of bootstrap iterations (reduced for testing, increase for production)
BOOTSTRAP_REPS <- 100

# =============================================================================
# LOAD PACKAGES
# =============================================================================

cat("Loading packages...\n")

required_packages <- c("nmaconsistent", "netmeta", "dplyr", "ggplot2")

for (pkg in required_packages) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    stop(sprintf("Package '%s' is required but not installed.\nInstall with: install.packages('%s')",
                 pkg, pkg))
  }
}

suppressPackageStartupMessages({
  library(nmaconsistent)
  library(netmeta)
  library(dplyr)
  library(ggplot2)
})

cat("All packages loaded successfully.\n\n")

# =============================================================================
# LOAD AND PREPARE DATA
# =============================================================================

cat("Loading data from:", DATA_FILE, "\n")

# MODIFY: Load your data
# Option 1: From CSV
# data <- read.csv(DATA_FILE, stringsAsFactors = FALSE)

# Option 2: From Excel (requires readxl package)
# library(readxl)
# data <- read_excel(DATA_FILE)

# Option 3: Use example data for testing
data(inconsistent_network)
data <- inconsistent_network
cat("  Using example data (inconsistent_network)\n")

# Ensure required columns exist
required_cols <- c("studlab", "treat1", "treat2", "TE", "seTE")
missing_cols <- setdiff(required_cols, names(data))

if (length(missing_cols) > 0) {
  stop("Missing required columns: ", paste(missing_cols, collapse = ", "),
       "\nRequired columns: ", paste(required_cols, collapse = ", "))
}

# Remove self-comparisons
n_before <- nrow(data)
data <- data[data$treat1 != data$treat2, ]
n_removed <- n_before - nrow(data)

if (n_removed > 0) {
  cat("  Removed", n_removed, "self-comparisons\n")
}

cat(sprintf("  Data loaded: %d comparisons\n", nrow(data)))
cat(sprintf("  Studies: %d\n", length(unique(data$studlab))))
cat(sprintf("  Treatments: %d\n\n",
            length(unique(c(data$treat1, data$treat2)))))

# =============================================================================
# FIT NMA MODEL
# =============================================================================

cat("Fitting network meta-analysis...\n")

fit <- netmeta::netmeta(
  TE = data$TE,
  seTE = data$seTE,
  treat1 = data$treat1,
  treat2 = data$treat2,
  studlab = data$studlab,
  sm = EFFECT_MEASURE,
  comb.fixed = FALSE,
  comb.random = TRUE
)

cat("  NMA model fitted\n")

# Display network info
net_summary <- get_network_summary(fit)
cat(sprintf("  Heterogeneity (τ²): %.3f\n", fit$tau.square))
cat(sprintf("  Network density: %.2f\n", net_summary$density))
cat(sprintf("  Loops: %d\n", net_summary$n_loops))

if (net_summary$n_loops == 0) {
  warning("Network has no closed loops. Inconsistency cannot be assessed.")
  cat("  Recommendation: Use global consistency tests instead\n\n")
}

cat("\n")

# =============================================================================
# GET RECOMMENDATION
# =============================================================================

cat("Getting method recommendation...\n")

recommendation <- recommend_method(fit, purpose = PURPOSE)

cat(sprintf("Recommended: %s\n", recommendation$primary))
cat(sprintf("Reason: %s\n", recommendation$rationale))
cat(sprintf("Alternatives: %s\n\n",
            paste(recommendation$alternatives, collapse = ", ")))

# =============================================================================
# RUN ANALYSIS
# =============================================================================

cat("Running inconsistency analysis...\n\n")

# Option 1: Run recommended method only
cat("Running recommended method:", recommendation$primary, "\n")

result <- switch(recommendation$primary,
  "KL Divergence" = kl_inconsistency(fit),
  "Local-Global Hybrid" = local_global_hybrid(fit),
  "Bootstrap" = bootstrap_inconsistency(fit, B = BOOTSTRAP_REPS),
  "Contrast-Based" = contrast_inconsistency(fit),
  kl_inconsistency(fit)  # Default
)

cat("Complete.\n\n")

# Option 2: Run all methods and compare
if (METHODS == "all") {
  cat("Running all methods for comparison...\n")
  cat("  (This may take a few minutes...)\n")

  comparison <- compare_all_methods(
    fit,
    methods = c("kl_divergence", "local_global_hybrid",
               "bootstrap", "contrast_based"),
    bootstrap_replications = BOOTSTRAP_REPS
  )

  cat("\n")
  print_comparison_summary(comparison)
}

# =============================================================================
# CREATE OUTPUT DIRECTORY
# =============================================================================

cat("\nCreating output directory...\n")

if (!dir.exists(OUTPUT_DIR)) {
  dir.create(OUTPUT_DIR, recursive = TRUE)
}
cat("Output directory:", OUTPUT_DIR, "\n\n")

# =============================================================================
# VISUALIZE AND SAVE
# =============================================================================

cat("Generating outputs...\n")

# Plot 1: Main results
p1 <- plot(result)
ggsave(file.path(OUTPUT_DIR, "01_main_result.png"),
       p1, width = 8, height = 6, dpi = 300)
cat("  ✓ 01_main_result.png\n")

# Plot 2: Network graph
p2 <- plot_network_with_inconsistency(fit, result)
ggsave(file.path(OUTPUT_DIR, "02_network_graph.png"),
       p2, width = 8, height = 6, dpi = 300)
cat("  ✓ 02_network_graph.png\n")

# Plot 3: Comparison (if all methods run)
if (exists("comparison")) {
  p3 <- plot_method_comparison(comparison$results,
                              network_name = "My Network")
  ggsave(file.path(OUTPUT_DIR, "03_method_comparison.png"),
         p3, width = 10, height = 6, dpi = 300)
  cat("  ✓ 03_method_comparison.png\n")
}

# Save R objects
saveRDS(list(
  data = data,
  fit = fit,
  result = result,
  recommendation = recommendation,
  comparison = if(exists("comparison")) comparison else NULL
), file.path(OUTPUT_DIR, "analysis_objects.rds"))
cat("  ✓ analysis_objects.rds\n")

# Export to CSV (if comparison run)
if (exists("comparison")) {
  export_comparison(comparison, output_dir = OUTPUT_DIR, prefix = "my_analysis")
}

# Generate text report
report_text <- sprintf("
INCONSISTENCY ANALYSIS REPORT
============================

Date: %s
Data: %s
Purpose: %s

NETWORK SUMMARY
---------------
Studies: %d
Treatments: %d
Comparisons: %d
Density: %.2f
Loops: %d
Multi-arm: %d
Heterogeneity (τ²): %.3f

RECOMMENDATION
---------------
Method: %s
Rationale: %s

RESULTS
-------
Inconsistency Detected: %s
",
  Sys.Date(),
  DATA_FILE,
  PURPOSE,
  net_summary$n_studies,
  net_summary$n_treatments,
  net_summary$n_comparisons,
  net_summary$density,
  net_summary$n_loops,
  net_summary$multi_arm_studies,
  fit$tau.square,
  recommendation$primary,
  recommendation$rationale,
  ifelse(
    !is.null(result$detected) && result$detected,
    "YES - See flagged comparisons",
    "NO - No evidence of inconsistency"
  )
)

writeLines(report_text, file.path(OUTPUT_DIR, "report.txt"))
cat("  ✓ report.txt\n")

cat("\n")

# =============================================================================
# SUMMARY
# =============================================================================

cat("========================================\n")
cat("ANALYSIS COMPLETE!\n")
cat("========================================\n\n")

cat("All outputs saved to:", OUTPUT_DIR, "\n\n")

cat("Generated files:\n")
cat("  - 01_main_result.png\n")
cat("  - 02_network_graph.png\n")
if (exists("comparison")) {
  cat("  - 03_method_comparison.png\n")
  cat("  - comparison_summary.csv\n")
}
cat("  - analysis_objects.rds\n")
cat("  - report.txt\n\n")

cat("Next steps:\n")
cat("  1. Review the plots\n")
cat("  2. Check the report.txt file\n")
cat("  3. Examine CSV files (if applicable)\n")
cat("  4. Consider clinical interpretation\n")
cat("  5. Report findings appropriately\n\n")

cat("Analysis complete! 🎉\n")
