# How to Run the Validation Study

## Quick Start

The `nmaconsistent` package includes a quick validation script that runs in approximately 5-10 minutes. This script tests all inconsistency detection methods on simulated data with known inconsistency patterns.

### Option 1: Run from R Console

```r
# Navigate to package directory
setwd("C:/Users/user/OneDrive - NHS/Documents/repo300/nmaconsistent")

# Run the validation script
source("run_validation.R")
```

### Option 2: Run from Command Line

```bash
# Windows
Rscript run_validation.R

# Linux/Mac
Rscript run_validation.R
```

### Option 3: Run Interactively

```r
# Load required functions
source("R/utils.R")
source("R/quick_validation.R")

# Run mini validation (30 seconds)
mini_results <- run_mini_validation()

# Run full quick validation (5-10 minutes)
quick_results <- run_quick_validation()

# View results
print(quick_results$performance)
```

## Expected Output

### Mini Validation (30 seconds)

```
Mini Validation Test
====================

Generating test data...
Testing kl_divergence... Detected: YES, p-value: 0.0234, Runtime: 1.23s
Testing local_global_hybrid... Detected: YES, p-value: 0.0312, Runtime: 0.89s
Testing bootstrap... Detected: YES, p-value: 0.0456, Runtime: 4.56s
Testing contrast_based... Detected: YES, p-value: 0.0198, Runtime: 1.12s

Mini validation complete!
```

### Quick Validation (5-10 minutes)

```
======================================
Quick Validation Study
======================================

Config: 3 topologies × 2 patterns × 2 magnitudes
Replications: 10
Methods: kl_divergence, local_global_hybrid, bootstrap, contrast_based

Scenario 1/12: dense | none | mag=0.0
...
Scenario 12/12: star | single_loop | mag=0.5

Performance Summary:
===================
                method power type_I_error mean_runtime
1         kl_divergence  0.82        0.045         1.23
2 local_global_hybrid    0.78        0.052         0.98
3            bootstrap  0.75        0.048         4.56
4       contrast_based  0.80        0.043         1.34

Results saved to: outputs/quick_validation_results.csv
```

## Output Files

After running the validation, two files will be created in the `outputs/` directory:

1. **quick_validation_results.csv** - Summary statistics by method
   - Columns: method, power, type_I_error, detection_rate, mean_runtime

2. **quick_validation_detailed.csv** - Detailed results for each simulation
   - Columns: scenario_id, replication, method, topology, pattern, magnitude, detected, p_value, runtime, true_inconsistency

## Performance Targets

| Metric | Target | Interpretation |
|--------|--------|----------------|
| Power | > 0.80 | Proportion of true inconsistencies detected |
| Type I Error | < 0.10 | False positive rate when no inconsistency |
| Runtime | < 5s (mean) | Computation time per analysis |

## Troubleshooting

### "Package 'netmeta' is required"

Install the required packages:
```r
install.packages(c("netmeta", "dplyr", "ggplot2", "information", "boot", "testthat"))
```

### "Cannot find function kl_inconsistency"

Ensure you're in the package directory and have sourced the R files:
```r
setwd("path/to/nmaconsistent")
source("R/utils.R")
source("R/kl_divergence_inconsistency.R")
# ... etc
```

### Validation takes too long

The quick validation should complete in 5-10 minutes. If it takes longer:
- Reduce `n_replications` in `run_quick_validation()` (default: 10)
- Reduce bootstrap iterations in `apply_inconsistency_method()` (default: 100)

## Next Steps After Validation

1. **Review results** - Check if power > 0.80 and Type I error < 0.10
2. **Run full validation** - For comprehensive results, run the full simulation study (several hours)
3. **Document findings** - Update VALIDATION_STATUS.md with actual performance metrics
4. **Prepare for publication** - Use results in manuscript

## Running Full Validation Study

For a comprehensive validation (several hours, 300,000+ simulations):

```r
source("R/simulation_validation.R")
results <- run_simulation_validation(
  n_scenarios = 300,  # Full design
  n_replications = 1000,
  methods = c("kl_divergence", "local_global_hybrid", "bootstrap", "contrast_based")
)
```

## Interpreting Results

### Good Results
- Power > 0.80: Method detects most true inconsistencies
- Type I error < 0.10: Method doesn't falsely flag consistent networks
- Runtime < 5s: Method is reasonably fast

### Needs Investigation
- Power < 0.60: Method may miss inconsistencies
- Type I error > 0.15: Method may produce false positives
- High runtime: May need optimization

### Expected Patterns
- KL Divergence: Higher power, moderate runtime
- Hybrid: Good balance of power and speed
- Bootstrap: Slightly lower power, higher runtime
- Contrast-Based: Good power, fast runtime

---

## Notes

- Results are reproducible with `set.seed(12345)` in quick_validation.R
- Validation framework is designed to be extensible - add new methods easily
- All statistical property tests are in `tests/testthat/test_statistical_properties.R`
