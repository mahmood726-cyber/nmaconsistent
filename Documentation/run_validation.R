# Quick Validation Study Script for nmaconsistent
# This script runs a lightweight validation study to verify methods work correctly
# Expected runtime: 5-10 minutes

cat("======================================\n")
cat("nmaconsistent Quick Validation Study\n")
cat("======================================\n\n")

# Check if package can be loaded
cat("Loading package...\n")
tryCatch({
  # Load functions from R directory
  source("R/utils.R")
  source("R/kl_divergence_inconsistency.R")
  source("R/local_global_hybrid.R")
  source("R/bootstrap_inconsistency.R")
  source("R/contrast_inconsistency.R")
  source("R/gnn_inconsistency.R")
  source("R/quick_validation.R")
  cat("Package loaded successfully!\n\n")
}, error = function(e) {
  cat("ERROR loading package:\n")
  cat(e$message)
  cat("\n\nPlease ensure all R files are in the R/ directory.\n")
  quit(status = 1)
})

# Run mini validation first
cat("Running mini validation (quick test)...\n")
cat("========================================\n\n")

mini_results <- run_mini_validation()

cat("\n\nMini validation complete!\n")
cat("======================================\n\n")

# Run full quick validation
cat("Running full quick validation study...\n")
cat("========================================\n")
cat("This will take approximately 5-10 minutes\n\n")

quick_results <- run_quick_validation()

cat("\n\n======================================\n")
cat("Validation Study Complete!\n")
cat("======================================\n\n")

# Display results
cat("Performance Summary:\n")
cat("====================\n")
print(quick_results$performance[, c("method", "power", "type_I_error", "mean_runtime")])

cat("\nInterpretation:\n")
cat("  Power: Proportion of true inconsistencies detected (target: >0.80)\n")
cat("  Type I error: False positive rate (target: 0.05)\n")
cat("  Runtime: Mean computation time in seconds\n\n")

# Check if results meet targets
cat("Target Assessment:\n")
cat("===================\n")

for (i in 1:nrow(quick_results$performance)) {
  method <- quick_results$performance$method[i]
  power <- quick_results$performance$power[i]
  typeI <- quick_results$performance$type_I_error[i]

  power_status <- if (!is.na(power) && power > 0.80) "PASS" else "NEEDS REVIEW"
  typeI_status <- if (!is.na(typeI) && typeI < 0.10) "PASS" else "NEEDS REVIEW"

  cat(sprintf("\n%s:\n", method))
  cat(sprintf("  Power %.2f: %s\n", power %||% NA, power_status))
  cat(sprintf("  Type I error %.3f: %s\n", typeI %||% NA, typeI_status))
}

cat("\n\nResults saved to:\n")
cat("  - outputs/quick_validation_results.csv (summary)\n")
cat("  - outputs/quick_validation_detailed.csv (full data)\n\n")

cat("Validation complete!\n")
