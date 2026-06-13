# Truth-recovery yardstick — nmaconsistent

**Verdict: VALIDATION of the standard design-by-treatment global test + two honest
negatives — the package's flagship novel KL method is computationally infeasible,
and the package fails to install due to a NAMESPACE bug.**

## Method
Known-truth network inconsistency: build 4-treatment networks (edges A-B, A-C, B-C,
B-D, C-D; true `d = {A:0, B:0.4, C:0.7, D:1.0}`) that are either CONSISTENT or
INCONSISTENT (a known loop-violation `delta` added to the B-C design). Measure the
detector's TYPE-I (false alarms under consistency, should be ~0.05) and POWER
(flag rate under injected inconsistency). Detector: `netmeta::decomp.design`, the
design-by-treatment interaction global test (Higgins 2012) — the standard omnibus
test the package wraps and benchmarks against. 30 reps/cell. (R loads
metafor/netmeta via the `.Renviron` `R_LIBS_USER` fix; run via PowerShell.)

## Results — design-by-treatment global test

| scenario                        | DBT flag rate |
|---------------------------------|--------------:|
| consistent (τ=0)                | 0.067 (type-I) |
| consistent (τ=0.05)             | 0.033 (type-I) |
| INCONSISTENT δ=0.4              | 0.333 (power)  |
| INCONSISTENT δ=0.4, τ=0.05      | 0.500 (power)  |
| INCONSISTENT δ=0.8              | 1.000 (power)  |

## Findings (all measured)
1. **VALIDATION — the standard DBT global test is well-calibrated.** Type-I is
   ~0.05 under consistency (0.067 / 0.033, within Monte-Carlo noise at n=30), and
   power rises monotonically with the inconsistency magnitude: a small loop
   violation (δ=0.4) is detected 33–50% of the time, a large one (δ=0.8) is
   detected 100%. This is the correct operating characteristic, and it is the test
   the package is built around.
2. **HONEST NEGATIVE — the flagship novel KL method is computationally
   infeasible.** `kl_inconsistency` consumed **2482 s of CPU over 42 minutes on a
   single small network** (the 5-treatment Senn2013 example) before being killed.
   It cannot be run across a simulation grid, and is impractical even for a single
   routine analysis. (The package's own benchmark/bake-off would inherit this
   cost.) This is why this harness uses the standard `decomp.design` test rather
   than the package's own method.
3. **PACKAGING BUG — the package does not install.** `R CMD INSTALL` fails with
   `undefined exports: enhanced_bakeoff, real_data_validation, simulation_validation`
   — the NAMESPACE exports three functions that do not exist in `R/`. (It also
   needs `patchwork`, an undeclared/optional plotting dependency.) Detection code
   must be sourced directly (`R/utils.R` + `R/kl_divergence_inconsistency.R`).
   → Fix the roxygen/NAMESPACE drift and declare `patchwork` in Suggests.

## What did NOT transfer
NPE/conformal machinery is estimator-of-μ specific; this is an inconsistency
*detector*, so the known-truth power/type-I harness (the same diagnostic-vs-truth
design used across the sweep) transferred. The standard test is run via netmeta
unchanged; the package's own novel methods were excluded for the infeasibility
reason above.

## Reproduce
```
Rscript truth-recovery/harness.R 30
Rscript truth-recovery/test-truth-recovery.R
```
