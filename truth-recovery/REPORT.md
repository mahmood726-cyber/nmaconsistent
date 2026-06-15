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

## Fix applied (truth-recovery-fix branch — packaging bug)
The NAMESPACE exported `enhanced_bakeoff`, `real_data_validation`, and
`simulation_validation` as functions, but no such functions exist — only the entry
points `run_enhanced_bakeoff` / `validate_real_data` / `run_simulation_validation`
(plus the S3 `print.`/`plot.` methods of those classes). The stray exports came
from roxygen doc-topic blocks (`@export` above `@name <topic>` + `NULL`). Removed
the stray `@export` in `R/enhanced_bakeoff.R`, `R/real_data_validation.R`,
`R/simulation_validation.R` and the matching `export(...)` lines in NAMESPACE.
`patchwork` was already declared in DESCRIPTION (Imports).

**Measured before→after:** `R CMD INSTALL` previously failed with
`undefined exports: enhanced_bakeoff, real_data_validation, simulation_validation`;
now `* DONE (nmaconsistent)`. `library(nmaconsistent)` loads (44 exports), the 3
stale symbols are gone, and the real entry points remain exported. The package's
detection code no longer needs to be `source()`d directly.

## What did NOT transfer
NPE/conformal machinery is estimator-of-μ specific; this is an inconsistency
*detector*, so the known-truth power/type-I harness transferred. The flagship novel
KL method remains computationally infeasible (finding 2, unchanged — not a code
bug). The standard DBT test is run via netmeta unchanged.

## Reproduce
```
Rscript truth-recovery/harness.R 30
Rscript truth-recovery/test-truth-recovery.R
R CMD INSTALL .    # now succeeds (was: undefined exports)
```
