# nmaconsistent: 5 Methods in 5 Minutes - Video Script

## Video Metadata
- **Title**: 5 Methods for Inconsistency Detection in Network Meta-Analysis
- **Duration**: 5 minutes
- **Target Audience**: Researchers, statisticians, evidence synthesis practitioners
- **Format**: Tutorial/Demo

---

## Script

### [0:00-0:30] Opening

**(Scene: Title slide with nmaconsistent logo)**

**Narrator**: "Welcome to nmaconsistent! In just 5 minutes, I'll show you 5 powerful methods for detecting inconsistency in network meta-analysis. Let's get started!"

**(Scene: Clean workspace, then transition to speaker)**

---

### [0:30-1:15] The Problem

**(Visual: Slide showing DBT limitations)**

**Narrator**: "Inconsistency occurs when direct evidence from one comparison disagrees with indirect evidence through another path. It's a critical issue that can undermine your entire analysis."

**(Visual: Bar chart showing DBT vs Target performance)**
- Type I error: DBT 0.12 vs Target 0.05
- Power: DBT 0.45 vs Target 0.80

**Narrator**: "The standard approach, the Design-by-Treatment or DBT model, has significant problems: high false positive rates of about 12% when we want 5%, and low power - detecting inconsistencies only about 45% of the time when they actually exist."

---

### [1:15-2:00] The Solution

**(Visual: 6 method cards appearing)**

**Narrator**: "nmaconsistent provides 6 advanced methods that address these issues:"

1. **KL Divergence** - Information theory approach
2. **Local-Global Hybrid** - Combines global and local tests
3. **Bayesian PPP** - Posterior predictive p-values
4. **Bootstrap** - Non-parametric resampling
5. **Contrast-Based** - Parsimonious modeling
6. **GNN/Heuristic** - Exploratory analysis (note: not validated!)

**Narrator**: "All methods include proper handling of multi-arm studies and corrected statistical formulas. And the best part? They're easy to use!"

---

### [2:00-3:30] Demo - Live Coding

**(Scene: RStudio or R console screen recording)**

**Narrator**: "Let me show you how easy it is. First, install the package from GitHub..."

```r
# Install
devtools::install_github("mahmood726-cyber/nmaconsistent")

# Load
library(nmaconsistent)
library(netmeta)

# Load example data
data(inconsistent_network)
```

**Narrator**: "Fit your network meta-analysis using netmeta..."

```r
fit <- netmeta::netmeta(
  TE = inconsistent_network$TE,
  seTE = inconsistent_network$seTE,
  treat1 = inconsistent_network$treat1,
  treat2 = inconsistent_network$treat2,
  studlab = inconsistent_network$studlab,
  sm = "OR"
)
```

**Narrator**: "Now detect inconsistency with one line of code..."

```r
result <- kl_inconsistency(fit)
print(result)
```

**(Show output appearing in console)**

**Narrator**: "And visualize the results!"

```r
plot(result)
plot_network_with_inconsistency(fit, result)
```

**(Show plots appearing)**

---

### [3:30-4:15] Method Comparison

**(Scene: Split screen - code on left, plots on right)**

**Narrator**: "For robust analysis, use multiple methods..."

```r
# Compare all methods
results <- compare_all_methods(fit)
print_comparison_summary(results)
```

**(Show comparison table)**

**Narrator**: "Look at that! KL divergence detected inconsistency at p=0.02. So did the hybrid method and bootstrap. The contrast-based method didn't detect it - this variation is normal and expected."

**Narrator**: "The package also gives you recommendations based on your network characteristics..."

```r
recommendation <- recommend_method(fit, purpose = "confirmatory")
print(recommendation$primary)
print(recommendation$rationale)
```

---

### [4:15-4:45] Key Features

**(Scene: Feature highlights with icons)**

**Narrator**: "Key features of nmaconsistent:"

- ✅ **Six methods** with validated statistical properties
- ✅ **Multi-arm support** - properly handles trials comparing >2 treatments
- ✅ **Visualizations** - publication-ready plots
- ✅ **Method comparison** - run all methods with one command
- ✅ **Recommendations** - AI-style guidance on which method to use
- ✅ **Comprehensive docs** - 7 vignettes covering everything

---

### [4:45-5:00] Call to Action

**(Scene: Final slide with links)**

**Narrator**: "Ready to improve your inconsistency detection? Get started now:"

- **Install**: `devtools::install_github("mahmood726-cyber/nmaconsistent")`
- **Documentation**: https://username.github.io/nmaconsistent/
- **GitHub**: https://github.com/mahmood726-cyber/nmaconsistent
- **Questions**: Open an issue or email mahmood726@gmail.com

**(Scene: Package logo + tagline)**

**Narrator**: "nmaconsistent - Advanced inconsistency detection for network meta-analysis. Better methods. Better research. Better decisions."

**(Fade to black with contact info)**

---

## Production Notes

### Visual Style
- Clean, modern aesthetic
- Color scheme: Blue (#007BC2) primary, green (#00AA4A) for success
- Font: Sans-serif, readable at small sizes
- Smooth transitions between scenes

### Screen Recording Tips
- Use 1080p resolution
- Clear, readable font size in R console
- Highlight code as it executes
- Show plot outputs clearly

### Audio
- Clear, professional narration
- Background music: subtle, upbeat
- Sound effects: minimal (button clicks, transitions)

### Distribution
- YouTube: Optimize for search (SEO tags)
- Website: Embed in documentation
- Conference: Loop at workshops
- Social media: Short clips for Twitter/LinkedIn

---

## Additional Video Ideas (Follow-up)

1. **Deep Dive: KL Divergence Method** (10 min)
2. **Handling Multi-Arm Studies** (8 min)
3. **Interpreting Results** (12 min)
4. **Validation Study Tutorial** (15 min)
5. **Real Data Case Study** (20 min)

---

**End of Script**
