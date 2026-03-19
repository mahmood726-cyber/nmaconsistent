# Troubleshooting Guide

## Common Issues and Solutions

This guide provides solutions to frequently encountered problems when using nmaconsistent.

---

## Installation Issues

### Issue: "Package 'netmeta' not available"

**Error Message:**
```
Error in library(netmeta) : there is no package called 'netmeta'
```

**Cause:** netmeta package is not installed.

**Solutions:**
```r
# Option 1: Install from CRAN
install.packages("netmeta")

# Option 2: Install development version
remotes::install_github("guido-s/netmeta")

# Option 3: Install all dependencies
install.packages(c("netmeta", "dplyr", "ggplot2", "information", "boot"))
```

### Issue: "Error compiling package" (Windows)

**Error Message:**
```
Error: .onLoad failed in loadNamespace() for 'nmaconsistent'
```

**Cause:** Rtools not installed or not in PATH.

**Solutions:**
1. Install Rtools from: https://cran.r-project.org/bin/windows/Rtools/
2. Add Rtools to system PATH
3. Restart R and try again:
```r
install.packages("nmaconsistent", type = "source")
```

### Issue: "Error compiling package" (Mac)

**Cause:** Xcode command line tools not installed.

**Solutions:**
```bash
# Install Xcode command line tools
xcode-select --install

# Then install package
install.packages("nmaconsistent")
```

---

## Data Issues

### Issue: "Self-comparisons in data"

**Error Message:**
```
Warning: Data contains self-comparisons (treat1 == treat2)
```

**Cause:** Data includes rows where treatment 1 equals treatment 2.

**Solution:**
```r
# Remove self-comparisons
data <- data[data$treat1 != data$treat2, ]

# Verify
nrow(data)  # Should be fewer rows
```

### Issue: "Missing seTE values"

**Error Message:**
```
Error: seTE column contains NA values
```

**Solutions:**
```r
# Option 1: Remove rows with missing seTE
data <- data[!is.na(data$seTE), ]

# Option 2: Impute with median (use with caution)
data$seTE[is.na(data$seTE)] <- median(data$seTE, na.rm = TRUE)

# Option 3: Calculate seTE from CI (if available)
# seTE = (upper - lower) / (2 * 1.96)
```

### Issue: "No variance in treatment column"

**Error Message:**
```
Error: All studies have the same treatment combination
```

**Cause:** Data has only one unique treatment comparison.

**Solution:**
```r
# Check unique comparisons
unique_comps <- unique(paste(data$treat1, data$treat2, sep = " vs "))
length(unique_comps)  # Should be > 1

# Need more diverse data for NMA
```

---

## Runtime Issues

### Issue: "No loops found in network"

**Error Message:**
```
Warning: Network has no closed loops
```

**Cause:** Network is star-shaped (all comparisons involve a common reference).

**Solutions:**
```r
# Check network structure
plot(fit)  # Visualize network
netgraph::netgraph(fit)  # Show network graph

# Check loop count
count_network_loops(fit)  # Returns 0

# If truly star-shaped:
# - Inconsistency cannot be assessed without loops
# - Use global consistency tests instead
# - Report that inconsistency assessment is not possible
```

### Issue: "Computationally slow" (bootstrap)

**Symptom:** Bootstrap takes very long time.

**Solutions:**
```r
# 1. Reduce iterations for testing
bootstrap_inconsistency(fit, B = 100)  # Instead of 1000

# 2. Use parallel processing
bootstrap_inconsistency(fit, B = 1000, parallel = TRUE, n_cores = 4)

# 3. Use faster method for initial analysis
kl_inconsistency(fit)  # Much faster

# 4. Check network size
# Large networks (>50 studies) naturally take longer
```

### Issue: "Convergence warnings" (Bayesian PPP)

**Error Message:**
```
Warning: MCMC did not converge
```

**Cause:** Bayesian model hasn't converged.

**Solutions:**
```r
# 1. Increase iterations
bayesian_ppp_inconsistency(stan_model, data, n_sim = 2000)

# 2. Check model diagnostics
# (Review trace plots, R-hat values)

# 3. Use simpler method
kl_inconsistency(fit)
```

### Issue: "Memory allocation error"

**Error Message:**
```
Error: cannot allocate vector of size X Mb
```

**Cause:** Network too large or too many bootstrap replications.

**Solutions:**
```r
# 1. Reduce bootstrap iterations
bootstrap_inconsistency(fit, B = 500)

# 2. Process in smaller batches
# Split network and analyze separately

# 3. Increase R memory limit
memory.limit(size = 8000)  # Windows only
```

---

## Method-Specific Issues

### KL Divergence

#### Issue: "NA in p_values"

**Cause:** Permutation test failed to converge.

**Solution:**
```r
# Increase number of permutations
kl_inconsistency(fit, n_permutations = 2000)
```

### Hybrid Method

#### Issue: "Stage 2 not run"

**Cause:** Stage 1 (global test) was not significant.

**Explanation:** By design, Stage 2 only runs if Stage 1 detects inconsistency.

**Solution:**
```r
# This is expected behavior
# To force Stage 2, use lower alpha:
local_global_hybrid(fit, alpha = 0.10)
```

### Bootstrap

#### Issue: "Bootstrap results differ each run"

**Cause:** Bootstrap is stochastic by design.

**Solution:**
```r
# Set seed for reproducibility
set.seed(12345)
result <- bootstrap_inconsistency(fit)
```

### Contrast-Based

#### Issue: "Model did not converge"

**Cause:** Optimization failed to find solution.

**Solutions:**
```r
# 1. Check network size (needs sufficient data)
# 2. Try different starting values
# 3. Use alternative method
kl_inconsistency(fit)
```

### GNN/Heuristic

#### Issue: "GNN probabilities are heuristic"

**Explanation:** GNN method is NOT a trained neural network.

**Solution:**
```r
# This is expected - see documentation
# Use validated methods (KL, Hybrid, Bootstrap) for publication
gnn_inconsistency(fit, model_type = "heuristic")

# For exploratory analysis only
```

---

## Network Structure Issues

### Issue: "Disconnected network"

**Symptom:** Some treatments not connected.

**Diagnosis:**
```r
# Check connectivity
netgraph::netgraph(fit)

# Check number of connected components
# (Should be 1 for a proper network)
```

**Solution:**
```r
# Need to ensure all treatments are connected
# Check data for treatment name spelling
unique_treatments <- unique(c(data$treat1, data$treat2))
sort(unique_treatments)
```

### Issue: "Too few studies"

**Symptom:** Methods fail or give unreliable results.

**Guidelines:**
- Minimum: 3 studies for simplest networks
- Recommended: 10+ studies for stable results
- Optimal: 20+ studies for reliable inconsistency detection

**Solution:**
```r
# Check study count
length(unique(data$studlab))

# If < 10, report limitation:
# "Results should be interpreted with caution due to limited data"
```

---

## Output Issues

### Issue: "Plot doesn't display"

**Symptom:** `plot()` returns nothing or error.

**Solutions:**
```r
# 1. Check plot object
p <- plot(result)
class(p)  # Should be "ggplot"

# 2. Explicitly print
print(p)

# 3. Save to file
ggsave("output.png", p)
```

### Issue: "Export fails"

**Error Message:**
```
Error in export_comparison(): could not find function
```

**Cause:** Using old function name or missing dplyr.

**Solution:**
```r
# Ensure dplyr is loaded
library(dplyr)
library(nmaconsistent)

# Try again
export_comparison(comparison, output_dir = "outputs")
```

---

## Platform-Specific Issues

### Windows

#### Issue: Path backslashes in file paths

**Error:**
```
Error: '\U' used without hex digits
```

**Solution:**
```r
# Use forward slashes
data <- read.csv("C:/Users/username/data.csv")

# Or double backslashes
data <- read.csv("C:\\Users\\username\\data.csv")
```

### Mac/Linux

#### Issue: Permission denied when writing files

**Error:**
```
Error: cannot open file 'outputs/file.csv': Permission denied
```

**Solution:**
```bash
# Create directory with proper permissions
mkdir -p outputs
chmod u+w outputs

# Then run R script
```

---

## Performance Issues

### Issue: "Package functions are slow"

**Diagnosis:**
```r
# Profile the function
library(profvis)
profvis::profvis({
  result <- kl_inconsistency(fit)
})

# Look for bottlenecks in the profile
```

**Optimization Tips:**
1. Use `parallel = TRUE` for bootstrap
2. Reduce network size for testing
3. Use faster methods (KL, Hybrid)
4. Consider pre-filtering data

### Issue: "High memory usage"

**Diagnosis:**
```r
# Check memory
pryr::mem_used()

# Profile memory
Rprofmem("profile.out")
# ... run your code ...
Rprofmem(NULL)
summaryRprofmem("profile.out")
```

**Solutions:**
1. Reduce bootstrap iterations
2. Process networks in batches
3. Remove intermediate objects
4. Increase available memory

---

## Getting Help

### Before Asking for Help

1. **Search existing issues:** https://github.com/mahmood726-cyber/nmaconsistent/issues
2. **Read documentation:** `vignette("faq")`
3. **Check your data:**
   ```r
   str(data)
   summary(data)
   any(is.na(data))
   ```

### Creating a Reproducible Example

When asking for help, provide:

```r
# 1. Session info
sessionInfo()

# 2. Sample data (or use built-in dataset)
data(inconsistent_network)

# 3. Your code
fit <- netmeta::netmeta(...)
result <- kl_inconsistency(fit)

# 4. Error message
# Include the full error text
```

### Where to Get Help

1. **Documentation:** `vignette("faq")`
2. **Issues:** https://github.com/mahmood726-cyber/nmaconsistent/issues
3. **Email:** mahmood726@gmail.com
4. **Discussions:** https://github.com/mahmood726-cyber/nmaconsistent/discussions

### What to Include in Your Question

- R and package versions
- Minimal reproducible example
- Full error message
- What you expected to happen
- What actually happened
- Session information (`sessionInfo()`)

---

## Still Stuck?

If none of these solutions work:

1. **Check for updates:**
   ```r
   update.packages("nmaconsistent")
   ```

2. **Reinstall package:**
   ```r
   remove.packages("nmaconsistent")
   devtools::install_github("mahmood726-cyber/nmaconsistent")
   ```

3. **Ask for help** with a minimal reproducible example.

---

## Known Limitations

These are not bugs, but expected behavior:

1. **Star networks** - Cannot assess inconsistency without loops
2. **Small networks** - Low power with < 10 studies
3. **GNN method** - Heuristic only, not validated
4. **Bootstrap** - Slow by design, this is expected
5. **No inconsistency** - "No evidence" ≠ "proven consistent"

---

## Contributing Fixes

Found a bug or have a fix?

```r
# 1. Fork the repository
# 2. Create branch: git checkout -b fix/my-fix
# 3. Make your changes
# 4. Add tests for your fix
# 5. Run checks: devtools::check()
# 6. Submit pull request
```

We welcome contributions! See [`CONTRIBUTING.md`](CONTRIBUTING.html) for details.

---

**Last Updated:** 2024
**Package Version:** 0.2.0
