#!/usr/bin/env Rscript
# Real-World Inconsistency Analysis Example
# This script demonstrates a complete analysis workflow
#
# Usage: Rscript real_world_analysis.R

# =============================================================================
# LOAD PACKAGES
# =============================================================================

cat("=== nmaconsistent Real-World Example ===\n\n")

suppressPackageStartupMessages({
  library(nmaconsistent)
  library(netmeta)
  library(dplyr)
  library(ggplot2)
})

# =============================================================================
# 1. LOAD AND PREPARE DATA
# =============================================================================

cat("Step 1: Loading data...\n")

# Use example dataset (smoking cessation pattern with known inconsistency)
# In practice, replace with: data <- read.csv("your_data.csv")
data(inconsistent_network)

# Examine data structure
cat(sprintf("  Studies: %d\n", length(unique(inconsistent_network$studlab))))
cat(sprintf("  Treatments: %d\n",
            length(unique(c(inconsistent_network$treat1,
                           inconsistent_network$treat2)))))
cat(sprintf("  Comparisons: %d\n\n", nrow(inconsistent_network)))

# Show first few rows
cat("Data preview:\n")
print(head(inconsistent_network, 3))
cat("\n")

# =============================================================================
# 2. FIT NETWORK META-ANALYSIS
# =============================================================================

cat("Step 2: Fitting NMA model...\n")

fit <- netmeta::netmeta(
  TE = inconsistent_network$TE,
  seTE = inconsistent_network$seTE,
  treat1 = inconsistent_network$treat1,
  treat2 = inconsistent_network$treat2,
  studlab = inconsistent_network$studlab,
  sm = "OR",
  comb.fixed = FALSE,
  comb.random = TRUE
)

cat("  NMA model fitted successfully\n")
cat(sprintf("  Between-study heterogeneity (τ²): %.3f\n\n", fit$tau.square))

# =============================================================================
# 3. GET NETWORK SUMMARY
# =============================================================================

cat("Step 3: Network characteristics...\n")

net_summary <- get_network_summary(fit)
cat(sprintf("  Network density: %.2f\n", net_summary$density))
cat(sprintf("  Number of loops: %d\n", net_summary$n_loops))
cat(sprintf("  Multi-arm studies: %d\n\n", net_summary$multi_arm_studies))

# =============================================================================
# 4. GET METHOD RECOMMENDATION
# =============================================================================

cat("Step 4: Getting method recommendation...\n")

recommendation <- recommend_method(fit, purpose = "confirmatory")

cat(sprintf("  Recommended method: %s\n", recommendation$primary))
cat(sprintf("  Rationale: %s\n", recommendation$rationale))
cat(sprintf("  Alternatives: %s\n\n",
            paste(recommendation$alternatives, collapse = ", ")))

# =============================================================================
# 5. RUN RECOMMENDED METHOD
# =============================================================================

cat("Step 5: Running recommended method...\n")

# Run the recommended method
result <- kl_inconsistency(fit)

cat(sprintf("  Analysis complete (%.2f seconds)\n\n", result$runtime))

# =============================================================================
# 6. CHECK FOR MULTI-ARM STRUCTURE
# =============================================================================

cat("Step 6: Checking multi-arm structure...\n")

if (net_summary$multi_arm_studies > 0) {
  multiarm_info <- verify_multi_arm_structure(fit)
  cat(sprintf("  Multi-arm studies detected: %d\n",
              multiarm_info$n_multi_arm_studies))
  cat("  Multi-arm handling: All methods properly account for correlation\n\n")
} else {
  cat("  No multi-arm studies in this network\n\n")
}

# =============================================================================
# 7. INTERPRET RESULTS
# =============================================================================

cat("Step 7: Interpreting results...\n")

if (length(result$flagged_loops) > 0) {
  cat("  ⚠️  INCONSISTENCY DETECTED\n")
  cat(sprintf("  Flagged loops: %s\n",
              paste(result$flagged_loops, collapse = ", ")))
  cat(sprintf("  Number flagged: %d\n", length(result$flagged_loops)))

  # Get p-values for flagged loops
  if (!is.null(result$p_values)) {
    flagged_p <- result$p_values[result$flagged_loops]
    cat(sprintf("  P-values: %s\n",
                paste(sprintf("%.3f", flagged_p), collapse = ", ")))
  }

  cat("\n  Interpretation:\n")
  cat("  Inconsistency detected between treatments. Potential causes:\n")
  cat("  - Clinical heterogeneity (population differences)\n")
  cat("  - Methodological differences (outcome measures)\n")
  cat("  - Publication bias\n")
  cat("  - True inconsistency in relative effects\n")
  cat("\n  Recommended actions:\n")
  cat("  1. Verify data quality and extraction\n")
  cat("  2. Consider subgroup analysis\n")
  cat("  3. Investigate specific comparisons\n")
  cat("  4. Report with caution in conclusions\n")

} else {
  cat("  ✅ NO INCONSISTENCY DETECTED\n")
  cat("  No significant inconsistency found in the network.\n")
  cat("\n  Interpretation:\n")
  cat("  The network appears consistent. However:\n")
  cat("  - Low power may miss true inconsistencies\n")
  cat("  - Consider multiple methods for confirmation\n")
  cat("  - Report as 'no evidence of inconsistency' (not 'proven consistent')\n")
}

cat("\n")

# =============================================================================
# 8. CREATE OUTPUT DIRECTORY
# =============================================================================

cat("Step 8: Creating output directory...\n")

output_dir <- "outputs"
if (!dir.exists(output_dir)) {
  dir.create(output_dir, recursive = TRUE)
  cat(sprintf("  Created directory: %s\n", output_dir))
} else {
  cat(sprintf("  Using existing directory: %s\n", output_dir))
}

cat("\n")

# =============================================================================
# 9. CREATE VISUALIZATIONS
# =============================================================================

cat("Step 9: Creating visualizations...\n")

# Plot 1: Method results
p1 <- plot(result)
ggsave(file.path(output_dir, "01_inconsistency_result.png"),
       p1, width = 8, height = 6, dpi = 300)
cat("  ✓ Saved: 01_inconsistency_result.png\n")

# Plot 2: Network graph with inconsistency
p2 <- plot_network_with_inconsistency(fit, result)
ggsave(file.path(output_dir, "02_network_graph.png"),
       p2, width = 8, height = 6, dpi = 300)
cat("  ✓ Saved: 02_network_graph.png\n")

# Plot 3: Network graph from netmeta
tryCatch({
  pdf(file.path(output_dir, "03_netgraph.pdf"), width = 8, height = 6)
  netgraph::netgraph(fit)
  dev.off()
  cat("  ✓ Saved: 03_netgraph.pdf\n")
}, error = function(e) {
  cat("  ⊗ Skipped: netgraph (netgraph package not available)\n")
})

cat("\n")

# =============================================================================
# 10. RUN ALL METHODS FOR COMPARISON
# =============================================================================

cat("Step 10: Running all methods for comparison...\n")
cat("  (This may take a few moments...)\n")

comparison <- compare_all_methods(
  fit,
  methods = c("kl_divergence", "local_global_hybrid",
             "bootstrap", "contrast_based"),
  bootstrap_replications = 100  # Reduced for speed
)

cat("\n")
print_comparison_summary(comparison)

# =============================================================================
# 11. CREATE COMPARISON PLOT
# =============================================================================

cat("\nStep 11: Creating comparison visualization...\n")

p3 <- plot_method_comparison(comparison$results,
                            network_name = "Inconsistent Network Example")
ggsave(file.path(output_dir, "04_method_comparison.png"),
       p3, width = 10, height = 6, dpi = 300)
cat("  ✓ Saved: 04_method_comparison.png\n")

# =============================================================================
# 12. GENERATE TEXT REPORT
# =============================================================================

cat("\nStep 12: Generating text report...\n")

# Get consensus info
rec <- comparison$recommendation

report_lines <- c(
  "========================================",
  "INCONSISTENCY ANALYSIS REPORT",
  "========================================",
  "",
  sprintf("Analysis Date: %s", Sys.Date()),
  sprintf("Analyst: nmaconsistent v0.2.0"),
  "",
  "----------------------------------------",
  "NETWORK CHARACTERISTICS",
  "----------------------------------------",
  sprintf("Dataset: Inconsistent Network Example"),
  sprintf("Studies: %d", net_summary$n_studies),
  sprintf("Treatments: %d", net_summary$n_treatments),
  sprintf("Comparisons: %d", net_summary$n_comparisons),
  sprintf("Network density: %.2f", net_summary$density),
  sprintf("Loops: %d", net_summary$n_loops),
  sprintf("Multi-arm studies: %d", net_summary$multi_arm_studies),
  sprintf("Between-study heterogeneity (τ²): %.3f", fit$tau.square),
  "",
  "----------------------------------------",
  "RECOMMENDATION",
  "----------------------------------------",
  sprintf("Consensus: %s", rec$consensus),
  sprintf("Confidence: %s", rec$confidence),
  sprintf("Methods detecting: %d/%d", rec$n_detected, rec$n_total),
  sprintf("Proportion: %.0f%%", rec$proportion * 100),
  "",
  sprintf("Action: %s", rec$action),
  "",
  "----------------------------------------",
  "METHOD RESULTS",
  "----------------------------------------"
)

# Add method results table
for (i in 1:nrow(comparison$summary)) {
  row <- comparison$summary[i, ]
  report_lines <- c(report_lines,
    "",
    sprintf("%s:", row$method),
    sprintf("  Detected: %s", ifelse(row$detected, "Yes", "No")),
    sprintf("  Significant: %s", ifelse(row$significant, "Yes (p<0.05)", "No")),
    sprintf("  Localized: %s", ifelse(row$localized, "Yes", "No")),
    sprintf("  Runtime: %.2f seconds", row$runtime),
    sprintf("  Status: %s", row$status)
  )
}

# Add interpretation
report_lines <- c(report_lines,
  "",
  "----------------------------------------",
  "INTERPRETATION",
  "----------------------------------------"
)

if (rec$n_detected >= rec$n_total / 2) {
  report_lines <- c(report_lines,
    "Multiple methods detected inconsistency.",
    "",
    "This suggests genuine inconsistency in the network.",
    "Investigate potential sources:",
    "  - Clinical heterogeneity (population differences)",
    "  - Methodological differences",
    "  - Publication bias",
    "  - True inconsistency in relative effects",
    "",
    "Consider:",
    "  - Subgroup analysis",
    "  - Sensitivity analysis",
    "  - Network meta-regression",
    "  - Reporting with caution"
  )
} else {
  report_lines <- c(report_lines,
    "Few or no methods detected inconsistency.",
    "",
    "This suggests the network is likely consistent, but:",
    "  - Low power may miss true inconsistencies",
    "  - Consider clinical context",
    "  - Report as 'no evidence of inconsistency'",
    "    (not 'proven consistent')"
  )
}

# Add footer
report_lines <- c(report_lines,
  "",
  "----------------------------------------",
  "FILES GENERATED",
  "----------------------------------------",
  "  01_inconsistency_result.png - Main results plot",
  "  02_network_graph.png - Network visualization",
  "  03_netgraph.pdf - Network graph (if available)",
  "  04_method_comparison.png - Method comparison plot",
  "",
  "----------------------------------------",
  "CONTACT & SUPPORT",
  "----------------------------------------",
  "  Package: nmaconsistent v0.2.0",
  "  Documentation: https://username.github.io/nmaconsistent/",
  "  Issues: https://github.com/mahmood726-cyber/nmaconsistent/issues",
  "  Email: mahmood726@gmail.com",
  "",
  "========================================",
  "END OF REPORT",
  "========================================"
)

# Write report
report_file <- file.path(output_dir, "inconsistency_report.txt")
writeLines(report_lines, report_file)

cat("  ✓ Saved: inconsistency_report.txt\n")
cat("\n")

# =============================================================================
# 13. EXPORT DETAILED RESULTS
# =============================================================================

cat("Step 13: Exporting detailed results...\n")

# Export comparison summary
write.csv(comparison$summary,
          file.path(output_dir, "comparison_summary.csv"),
          row.names = FALSE)
cat("  ✓ Saved: comparison_summary.csv\n")

# Save R objects
saveRDS(list(
  fit = fit,
  result = result,
  comparison = comparison,
  recommendation = recommendation
), file.path(output_dir, "analysis_objects.rds"))
cat("  ✓ Saved: analysis_objects.rds\n")

# =============================================================================
# 14. FINAL SUMMARY
# =============================================================================

cat("\n")
cat("========================================\n")
cat("ANALYSIS COMPLETE!\n")
cat("========================================\n\n")

cat("Summary:\n")
cat(sprintf("  Network: %d studies, %d treatments\n",
            net_summary$n_studies, net_summary$n_treatments))
cat(sprintf("  Methods used: %d\n", nrow(comparison$summary)))
cat(sprintf("  Methods detecting inconsistency: %d/%d\n",
            rec$n_detected, rec$n_total))
cat(sprintf("  Recommendation: %s\n\n", rec$consensus))

cat("All outputs saved to:", output_dir, "\n")
cat("\nNext steps:\n")
cat("  1. Review the plots in the outputs folder\n")
cat("  2. Read the text report (inconsistency_report.txt)\n")
cat("  3. Explore detailed CSV files\n")
cat("  4. Consider clinical interpretation\n")
cat("  5. Report findings appropriately\n\n")

cat("Thank you for using nmaconsistent! 🚀\n")
