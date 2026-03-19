# nmaconsistent News

## Version 0.2.0 (2024-01-XX)

### Major Enhancements

#### Multi-Arm Study Support
- Added `identify_multi_arm_studies()` function to KL divergence method
- Added `calculate_multi_arm_covariance()` for proper covariance matrices
- Added `identify_multi_arm_structure()` to hybrid method
- Added `adjust_nodesplit_se_multi_arm()` for SE adjustment
- Added Bayesian PPP multi-arm support functions
- Added `create_mock_netmeta_multiarm()` test helper
- Added `verify_multi_arm_structure()` verification function
- Added `test_multi_arm_covariance()` testing function

#### Validation Framework
- Added comprehensive simulation validation framework
- Added `run_simulation_validation()` for full validation studies
- Added `run_quick_validation()` for rapid testing (5-10 min)
- Added `run_mini_validation()` for single-scenario checks
- Created `R/quick_validation.R` script

#### Documentation
- Added 4 new vignettes:
  - simulation_validation.Rmd
  - real_data_examples.Rmd
  - multi_arm_studies.Rmd
  - faq.Rmd
- Updated README with honest validation status
- Updated method_comparison vignette with validation notice
- Added ROADMAP.md with development timeline

### Bug Fixes

#### Statistical Method Fixes
- Fixed Issue 1.1: KL divergence now accounts for correlation between direct/indirect evidence
- Fixed Issue 2.2: Hybrid method uses correct SE pooling formula: `sqrt(1 / sum(1/se_i^2))`
- Fixed Issue 3.1: Bayesian PPP uses two-sided p-value calculation
- Fixed Issue 3.2: Bayesian PPP properly generates from N(θ, se² + τ²)
- Fixed Issue 4.1: Bootstrap preserves multi-arm study structure
- Fixed Issue 4.2: Bootstrap uses two-sided p-value with centered distribution
- Fixed Issue 5.1: Contrast-based method uses full covariance matrix with τ²
- Fixed Issue 6.1: GNN documentation now honest about heuristic nature (not trained ML)
- Fixed Issue 7.2: Simulation validation now calls real methods instead of hardcoded results

### Test Infrastructure
- Added `tests/testthat/test_statistical_properties.R` with 15 statistical tests
- Tests for Type I error, power, coverage probability
- Tests for multi-arm study support
- Tests for correct SE pooling formula
- Tests for covariance matrix structure

## Version 0.1.0 (2023-XX-XX)

### Initial Release

#### Methods Implemented
- KL Divergence Inconsistency
- Local-Global Hybrid Inconsistency
- Bayesian Posterior Predictive Inconsistency
- Bootstrap Inconsistency Detection
- Contrast-Based Inconsistency Model
- Graph Neural Network / Heuristic Scoring

#### Features
- Six inconsistency detection methods
- Network topology support (dense, sparse, star, loop)
- Multi-method comparison
- Visualization tools
- Export to various formats

#### Documentation
- README with quick start guide
- Getting started vignette
- Method comparison vignette
- Case studies vignette
- Roxygen2 documentation for all functions

---
