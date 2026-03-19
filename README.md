# nmaconsistent

> Advanced Inconsistency Detection Methods for Network Meta-Analysis

## Overview

`nmaconsistent` implements six state-of-the-art methods for detecting inconsistency in network meta-analysis (NMA), addressing critical flaws in existing approaches like the Design-by-Treatment (DBT) model.

## Problem Statement

The widely-used DBT model for inconsistency detection suffers from:
- **High Type I error rates** (~0.12 vs. nominal 0.05)
- **Low statistical power** (~45% for moderate inconsistencies)
- **Poor localization** - cannot identify where inconsistency occurs

## Solution

This package provides six advanced methods for inconsistency detection with methodologically sound implementations.

### Current Status (Version 0.2.0)

| Method | Status | Multi-Arm Support | Key Fixes |
|--------|--------|-------------------|-----------|
| KL Divergence | ✅ Implemented | ✅ Correlation adjustment | Fixed Issue 1.1: Accounts for direct/indirect correlation |
| Local-Global Hybrid | ✅ Implemented | ✅ SE adjustment | Fixed Issue 2.2: Uses correct SE pooling `sqrt(1/sum(1/se²))` |
| Bayesian PPP | ✅ Implemented | ✅ Posterior adjustment | Fixed Issue 3.1: Two-sided p-value; Issue 3.2: N(θ, se²+τ²) |
| Bootstrap | ✅ Implemented | ✅ Preserves structure | Fixed Issue 4.1: Multi-arm structure; Issue 4.2: Two-sided p-value |
| Contrast-Based | ✅ Implemented | ✅ Full covariance matrix | Fixed Issue 5.1: Uses full covariance with τ² |
| GNN / Heuristic | ⚠️ Exploratory only | ❌ N/A | Fixed Issue 6.1: Documentation honest about heuristic nature |

**Important Notes:**
- **GNN/Heuristic** is a rule-based scoring method, NOT a trained neural network. Use for exploratory analysis only.
- **Statistical fixes** applied to all methods address known methodological issues (see NEWS.md)
- **Validation**: Framework ready; full simulation study ongoing (see `vignettes/simulation_validation.Rmd`)
- For publication: Use multiple methods (KL, Hybrid, Bootstrap) alongside established approaches like DBT

## Installation

```r
# Development version from GitHub
# devtools::install_github("mahmood726-cyber/nmaconsistent")

# Install dependencies
install.packages(c("netmeta", "dplyr", "ggplot2", "patchwork",
                   "information", "rstan", "boot", "testthat"))
```

## Quick Start

```r
library(nmaconsistent)
library(netmeta)

# Load example data
data(smoking_ceased)

# Fit NMA model
fit <- netmeta::netmeta(smoking_ceased)

# Detect inconsistency using KL divergence
result <- kl_inconsistency(fit)
print(result)

# Visualize results
plot(result)
```

## Methods

### 1. KL Divergence Inconsistency
Detects inconsistency by measuring distributional differences between direct and indirect evidence.

```r
kl_inconsistency(network, loop = NULL, threshold = 0.05)
```

### 2. Local-Global Hybrid
Combines global (DBT) and local (node-splitting) tests with hierarchical error control.

```r
local_global_hybrid(network, alpha = 0.05)
```

### 3. Bayesian Posterior Predictive
Uses posterior predictive p-values for inconsistency detection in Bayesian NMA.

```r
bayesian_ppp_inconsistency(stan_model, data, n_sim = 1000)
```

### 4. Bootstrap Inconsistency
Non-parametric bootstrap resampling to assess inconsistency stability.

```r
bootstrap_inconsistency(network, B = 1000, conf_level = 0.95)
```

### 5. Contrast-Based Inconsistency
Models inconsistency at the contrast level for more parsimonious estimation.

```r
contrast_inconsistency(network)
```

### 6. Graph-Based Heuristic Scoring
Uses graph network features and statistical rules to identify potential inconsistency patterns.

**WARNING:** This is a heuristic approach using graph-based scoring rules, NOT a trained Graph Neural Network. The probabilities are heuristic scores, not calibrated predictive probabilities. For validated inconsistency detection, use kl_inconsistency(), local_global_hybrid(), or bootstrap_inconsistency().

```r
gnn_inconsistency(network, model_type = "heuristic")
```

## Documentation

### Vignettes

- [Getting Started](vignettes/getting_started.html) - Introduction and basic usage
- [Method Comparison](vignettes/method_comparison.html) - Detailed comparison of methods
- [Case Studies](vignettes/case_studies.html) - Worked examples
- [Simulation Validation](vignettes/simulation_validation.html) - Running validation studies
- [Real Data Examples](vignettes/real_data_examples.html) - Applications to clinical datasets
- [Multi-Arm Studies](vignettes/multi_arm_studies.html) - Handling multi-arm trials
- [FAQ](vignettes/faq.html) - Frequently asked questions

### Additional Resources

- [NEWS.md](NEWS.md) - Version history and changes
- [CONTRIBUTING.md](CONTRIBUTING.md) - Contributing guidelines
- [LICENSE](LICENSE) - MIT License

## Key Features

### Multi-Arm Study Support
All methods properly handle multi-arm trials (studies comparing >2 treatments):
- **Bootstrap**: Resamples by study (preserves correlation structure)
- **Contrast-Based**: Uses full covariance matrix with τ²
- **KL Divergence**: Adjusts correlation for multi-arm studies
- **Hybrid**: Adjusts SE for multi-arm precision gains
- **Bayesian PPP**: Posterior predictive adjustments

### Statistical Fixes Applied

The package includes critical methodological fixes identified through review:

| Issue | Original Problem | Fix Applied |
|-------|------------------|-------------|
| 1.1 | KL divergence ignores direct/indirect correlation | `estimate_direct_indirect_correlation()` |
| 2.2 | Incorrect SE pooling formula | `sqrt(1 / sum(1/se²))` |
| 3.1 | One-sided PPP calculation | Two-sided: `2 * min(p, 1-p)` |
| 3.2 | Wrong posterior distribution | `N(θ, se² + τ²)` |
| 4.1 | Bootstrap ignores multi-arm | Resample by study, not comparison |
| 4.2 | One-sided bootstrap p-value | Two-sided with centered distribution |
| 5.1 | Diagonal covariance only | Full covariance with τ² |
| 6.1 | Misleading GNN documentation | Honest: heuristic scoring only |

### Quick Validation

Run a quick validation study in 5-10 minutes:

```r
source("R/quick_validation.R")
results <- run_quick_validation()
print(results$summary)
```

## Development Status

[![R-CMD-check](https://github.com/mahmood726-cyber/nmaconsistent/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/mahmood726-cyber/nmaconsistent/actions/workflows/R-CMD-check.yaml)

### Version 0.2.0 (Current)

**Completed:**
- ✅ Six inconsistency detection methods implemented
- ✅ Multi-arm study support across all methods
- ✅ Statistical methodological fixes (10 issues)
- ✅ Simulation validation framework
- ✅ Seven comprehensive vignettes
- ✅ Statistical property tests
- ✅ GitHub Actions CI workflow

**In Progress:**
- ⏳ Full simulation validation study
- ⏳ Real data validation on 10+ datasets
- ⏳ Publication manuscript

**Planned:**
- 📋 CRAN submission
- 📋 Shiny app for interactive analysis
- 📋 Additional methods (cross-design, NMA regression)

## Citation

If you use this package, please cite:

```
Ahmad M (2024). nmaconsistent: Advanced Inconsistency Detection Methods for
Network Meta-Analysis. R package version 0.2.0.
https://github.com/mahmood726-cyber/nmaconsistent
```

Associated manuscripts:

- Ahmad M, Khan L (2024). Ensemble Network Meta-Analysis (E-NMA): A Multi-Method
  Consensus Framework for Inconsistency-Robust Evidence Synthesis. *Manuscript in preparation.*
- Ahmad M, Khan L (2024). The Spectral Network Meta-Analysis (S-NMA): Detecting
  Inconsistency via Graph Laplacian Eigen-Decomposition. *Manuscript in preparation.*

## License

MIT License - see [LICENSE](LICENSE) file.

## Contributing

Contributions are welcome! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## Acknowledgments

This package implements methods from:
- Spineli LM (2024) - KL divergence approach
- Donegan S, et al. (2019) - Local-global testing
- Jackson D, et al. (2014) - Inconsistency detection
- Dias S, et al. (2013) - Multi-arm covariance structures

## References

- Spineli LM (2024). KL divergence for inconsistency detection in network meta-analysis. *Research Synthesis Methods*.
- Jackson D, et al. (2014). Inconsistency in network meta-analysis. *Statistics in Medicine*.
- Donegan S, et al. (2019). Network meta-analysis for comparing treatments. *Applied Statistics*.
