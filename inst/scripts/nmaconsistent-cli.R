#!/usr/bin/env Rscript
# nmaconsistent Command Line Interface
# Usage: Rscript nmaconsistent-cli.R [command] [options]

# Suppress startup messages
suppressPackageStartupMessages({
  library(optparse)
})

# =============================================================================
# OPTION PARSING
# =============================================================================

option_list <- list(
  make_option(c("v", "version"), action = "store_true",
              help = "Show package version"),
  make_option(c("h", "help"), action = "store_true",
              help = "Show this help message"),
  make_option(c("d", "data"), type = "character",
              help = "Data file (CSV format)"),
  make_option(c("o", "output"), type = "character", default = "outputs",
              help = "Output directory (default: outputs)"),
  make_option(c("m", "methods"), type = "character", default = "all",
              help = "Methods to run: all, kl, hybrid, bootstrap, contrast"),
  make_option(c("f", "format"), type = "character", default = "csv",
              help = "Output format: csv, json, rds, txt"),
  make_option(c("p", "purpose"), type = "character", default = "confirmatory",
              help = "Analysis purpose: exploratory, confirmatory, validation"),
  make_option(c("b", "bootstrap-reps"), type = "integer", default = 100,
              help = "Bootstrap replications (default: 100)")
)

# Parse options
opt <- parse_args(OptionParser(option_list = option_list))

# Show help if requested
if (opt$help || opt$version) {
  if (opt$version) {
    cat("nmaconsistent version 0.2.0\n")
  }

  if (opt$help || opt$version) {
    cat("\nUsage: Rscript nmaconsistent-cli.R [command] [options]\n\n")
    cat("Commands:\n")
    cat("  analyze     Run inconsistency analysis\n")
    cat("  compare     Compare all methods\n")
    cat("  recommend   Get method recommendation\n")
    cat("  validate    Run validation study\n")
    cat("  benchmark   Run performance benchmarks\n")
    cat("\nOptions:\n")
    cat("  -d, --data FILE       Input data file (CSV)\n")
    cat("  -o, --output DIR      Output directory (default: outputs)\n")
    cat("  -m, --methods M       Methods: all, kl, hybrid, bootstrap, contrast\n")
    cat("  -f, --format FMT       Output format: csv, json, rds, txt\n")
    cat("  -p, --purpose P       Purpose: exploratory, confirmatory, validation\n")
    cat("  -b, --bootstrap-reps N Bootstrap replications (default: 100)\n")
    cat("  -v, --version         Show version\n")
    cat("  -h, --help            Show this help\n")
    cat("\nExamples:\n")
    cat("  Rscript nmaconsistent-cli.R analyze -d mydata.csv\n")
    cat("  Rscript nmaconsistent-cli.R compare -d mydata.csv -m kl,hybrid\n")
    cat("  Rscript nmaconsistent-cli.R recommend -d mydata.csv -p confirmatory\n")
    cat("\nFor more information:\n")
    cat("  https://github.com/mahmood726-cyber/nmaconsistent\n")
  }

  quit(save = "no")
}

# Check if command provided
if (length(args) == 0) {
  cat("Error: No command specified\n\n")
  cat("Usage: Rscript nmaconsistent-cli.R [command] [options]\n")
  cat("Run 'Rscript nmaconsistent-cli.R -h' for help\n")
  quit(status = 1)
}

# =============================================================================
# LOAD PACKAGES
# =============================================================================

cat("Loading nmaconsistent...\n")

if (!requireNamespace("nmaconsistent", quietly = TRUE)) {
  cat("Error: Package 'nmaconsistent' is not installed.\n")
  cat("Install with: devtools::install_github('mahmood726-cyber/nmaconsistent')\n")
  quit(status = 1)
}

library(nmaconsistent)
library(netmeta)
library(dplyr)

cat("Package loaded successfully.\n\n")

# =============================================================================
# COMMAND EXECUTION
# =============================================================================

command <- args[1]

# Execute command
result <- switch(command,

  # -------------------------------------------------------------------------
  # COMMAND: analyze
  # -------------------------------------------------------------------------
  "analyze" = {
    cat("Command: ANALYZE\n")
    cat("================\n\n")

    # Check data file
    if (is.null(opt$data) || opt$data == "") {
      cat("Error: --data option is required for 'analyze' command\n")
      cat("Example: Rscript nmaconsistent-cli.R analyze -d mydata.csv\n")
      quit(status = 1)
    }

    # Check if file exists
    if (!file.exists(opt$data)) {
      cat(sprintf("Error: Data file not found: %s\n", opt$data))
      quit(status = 1)
    }

    cat(sprintf("Data file: %s\n", opt$data))

    # Load data
    data <- tryCatch({
      read.csv(opt$data, stringsAsFactors = FALSE)
    }, error = function(e) {
      cat(sprintf("Error loading data: %s\n", e$message))
      quit(status = 1)
    })

    cat(sprintf("  Loaded %d rows\n\n", nrow(data)))

    # Fit NMA
    cat("Fitting NMA model...\n")
    fit <- netmeta::netmeta(
      TE = data$TE,
      seTE = data$seTE,
      treat1 = data$treat1,
      treat2 = data$treat2,
      studlab = data$studlab,
      sm = "OR"
    )
    cat("  Model fitted\n\n")

    # Get recommendation
    cat("Getting method recommendation...\n")
    recommendation <- recommend_method(fit, purpose = opt$purpose)
    cat(sprintf("  Recommended: %s\n", recommendation$primary))
    cat(sprintf("  Rationale: %s\n\n", recommendation$rationale))

    # Run recommended method
    cat("Running analysis...\n")

    result <- switch(recommendation$primary,
      "KL Divergence" = kl_inconsistency(fit),
      "Local-Global Hybrid" = local_global_hybrid(fit),
      "Bootstrap" = bootstrap_inconsistency(fit, B = opt$`bootstrap-reps`),
      contrast_inconsistency(fit)
    )

    cat("  Analysis complete\n\n")

    # Save result
    if (!dir.exists(opt$output)) {
      dir.create(opt$output, recursive = TRUE)
    }

    output_file <- file.path(opt$output, sprintf("analysis_result.%s", opt$format))

    switch(opt$format,
      "csv" = {
        # Export as CSV (summary)
        summary_df <- data.frame(
          method = recommendation$primary,
          detected = result$detected %||% NA,
          p_value = result$p_value %||% NA,
          runtime = result$runtime %||% NA
        )
        write.csv(summary_df, output_file, row.names = FALSE)
      },
      "json" = {
        # Export as JSON
        jsonlite::write_json(result, output_file, pretty = TRUE)
      },
      "rds" = {
        # Export as RDS
        saveRDS(result, output_file)
      },
      "txt" = {
        # Export as text
        sink(output_file)
        print(result)
        sink()
      }
    )

    cat(sprintf("Results saved to: %s\n", output_file))

    result
  },

  # -------------------------------------------------------------------------
  # COMMAND: compare
  # -------------------------------------------------------------------------
  "compare" = {
    cat("Command: COMPARE ALL METHODS\n")
    cat("===========================\n\n")

    # Check data file
    if (is.null(opt$data) || opt$data == "") {
      cat("Error: --data option is required for 'compare' command\n")
      quit(status = 1)
    }

    if (!file.exists(opt$data)) {
      cat(sprintf("Error: Data file not found: %s\n", opt$data))
      quit(status = 1)
    }

    # Load data
    data <- read.csv(opt$data, stringsAsFactors = FALSE)

    # Fit NMA
    cat("Fitting NMA model...\n")
    fit <- netmeta::netmeta(
      TE = data$TE,
      seTE = data$seTE,
      treat1 = data$treat1,
      treat2 = data$treat2,
      studlab = data$studlab,
      sm = "OR"
    )
    cat("  Done\n\n")

    # Determine methods
    methods_to_use <- switch(opt$methods,
      "all" = c("kl_divergence", "local_global_hybrid",
               "bootstrap", "contrast_based"),
      "kl" = "kl_divergence",
      "hybrid" = "local_global_hybrid",
      "bootstrap" = "bootstrap",
      "contrast" = "contrast_based",
      "kl_divergence"  # default
    )

    cat(sprintf("Methods: %s\n\n", paste(methods_to_use, collapse = ", ")))

    # Run comparison
    cat("Running comparison (this may take a few minutes)...\n")

    comparison <- compare_all_methods(
      fit,
      methods = methods_to_use,
      bootstrap_replications = opt$`bootstrap-reps`
    )

    cat("\n")
    print_comparison_summary(comparison)

    # Save results
    if (!dir.exists(opt$output)) {
      dir.create(opt$output, recursive = TRUE)
    }

    output_file <- file.path(opt$output, sprintf("comparison.%s", opt$format))

    switch(opt$format,
      "csv" = {
        write.csv(comparison$summary, output_file, row.names = FALSE)
      },
      "json" = {
        jsonlite::write_json(comparison$summary, output_file, pretty = TRUE)
      },
      "rds" = {
        saveRDS(comparison, output_file)
      },
      "txt" = {
        sink(output_file)
        print_comparison_summary(comparison)
        sink()
      }
    )

    cat(sprintf("\nResults saved to: %s\n", output_file))

    comparison
  },

  # -------------------------------------------------------------------------
  # COMMAND: recommend
  # -------------------------------------------------------------------------
  "recommend" = {
    cat("Command: GET METHOD RECOMMENDATION\n")
    cat("================================\n\n")

    # Check data file
    if (is.null(opt$data) || opt$data == "") {
      cat("Error: --data option is required for 'recommend' command\n")
      quit(status = 1)
    }

    if (!file.exists(opt$data)) {
      cat(sprintf("Error: Data file not found: %s\n", opt$data))
      quit(status = 1)
    }

    # Load data
    data <- read.csv(opt$data, stringsAsFactors = FALSE)

    # Fit NMA
    cat("Fitting NMA model...\n")
    fit <- netmeta::netmeta(
      TE = data$TE,
      seTE = data$seTE,
      treat1 = data$treat1,
      treat2 = data$treat2,
      studlab = data$studlab,
      sm = "OR"
    )
    cat("  Done\n\n")

    # Get recommendation
    cat("Getting recommendation...\n\n")

    recommendation <- recommend_method(fit, purpose = opt$purpose)

    cat("=== RECOMMENDATION ===\n\n")
    cat(sprintf("Purpose: %s\n", opt$purpose))
    cat(sprintf("Recommended Method: %s\n", recommendation$primary))
    cat(sprintf("\nRationale:\n%s\n\n", recommendation$rationale))
    cat(sprintf("Alternatives:\n%s\n\n",
                paste(recommendation$alternatives, collapse = "\n")))

    cat("Method Details:\n")
    details <- recommendation$method_details
    cat(sprintf("  Description: %s\n", details$description))
    cat(sprintf("  Strengths:\n  - %s\n",
                paste(details$strengths, collapse = "\n  - ")))
    cat(sprintf("  Limitations:\n  - %s\n",
                paste(details$limitations, collapse = "\n  - ")))
    cat(sprintf("  Runtime: %s\n", details$runtime))
    cat(sprintf("  Multi-arm support: %s\n", details$multi_arm))

    recommendation
  },

  # -------------------------------------------------------------------------
  # COMMAND: validate
  # -------------------------------------------------------------------------
  "validate" = {
    cat("Command: RUN VALIDATION STUDY\n")
    cat("============================\n\n")

    cat("Running quick validation (5-10 minutes)...\n\n")

    source("R/quick_validation.R")

    results <- run_quick_validation()

    cat("\nValidation complete!\n")
    cat(sprintf("Results saved to: %s\n", opt$output))

    results
  },

  # -------------------------------------------------------------------------
  # COMMAND: benchmark
  # -------------------------------------------------------------------------
  "benchmark" = {
    cat("Command: RUN BENCHMARKS\n")
    cat("====================\n\n")

    cat("This command creates mock networks and benchmarks all methods.\n")
    cat("Note: No data file required for benchmarking.\n\n")

    # Create test network
    network <- create_mock_netmeta(n_studies = 20, n_treatments = 4)

    cat(sprintf("Test network: %d studies, %d treatments\n\n",
                length(unique(network$studlab)),
                length(network$treats)))

    # Run benchmarks
    cat("Running benchmarks (this may take a few minutes)...\n\n")

    bench_results <- benchmark_methods(
      network,
      n_reps = 5,
      methods = c("kl_divergence", "local_global_hybrid", "contrast_based")
    )

    cat("\nBenchmark Results:\n")
    print(attr(bench_results, "summary"))

    # Save results
    if (!dir.exists(opt$output)) {
      dir.create(opt$output, recursive = TRUE)
    }

    output_file <- file.path(opt$output, "benchmark_results.csv")
    write.csv(attr(bench_results, "summary"), output_file, row.names = FALSE)

    cat(sprintf("\nResults saved to: %s\n", output_file))

    bench_results
  },

  # -------------------------------------------------------------------------
  # UNKNOWN COMMAND
  # -------------------------------------------------------------------------
  {
    cat(sprintf("Error: Unknown command '%s'\n\n", command))
    cat("Available commands:\n")
    cat("  analyze     Run inconsistency analysis\n")
    cat("  compare     Compare all methods\n")
    cat("  recommend   Get method recommendation\n")
    cat("  validate    Run validation study\n")
    cat("  benchmark   Run performance benchmarks\n")
    cat("\nRun 'Rscript nmaconsistent-cli.R -h' for help\n")
    quit(status = 1)
  }
)

cat("\nDone!\n")
