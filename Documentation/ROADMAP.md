# NMA Consistent Package - Roadmap to Production

## Executive Summary

This roadmap outlines the path to making `nmaconsistent` a production-ready R package suitable for CRAN submission and publication in a statistical methods journal. The package currently implements 6 advanced inconsistency detection methods for Network Meta-Analysis with methodologically sound implementations.

---

## Phase 1: Complete Validation & Generate Evidence (Weeks 1-4)

### 1.1 Run Full Simulation Study
**Goal:** Generate actual performance metrics for all methods

**Tasks:**
- [ ] Run full simulation validation (300 scenarios × 1000 replications)
- [ ] Generate performance metrics report
- [ ] Create visualization plots for all metrics
- [ ] Compare against DBT baseline
- [ ] Document sensitivity analyses

**Deliverables:**
- Performance CSV files (results, performance, scenarios)
- Validation report PDF
- Performance comparison plots
- Sensitivity analysis results

**Estimated Effort:** 40 hours

---

### 1.2 Real Data Validation
**Goal:** Validate methods on published clinical datasets

**Datasets to Include:**
1. Smoking cessation (netmeta::smoking_ceased)
2. Thrombolytic drugs (known inconsistency patterns)
3. Depression (Cipriani et al., 2018)
4. Diabetes (SGLT2 inhibitors)
5. Antidepressants (multiple networks)

**Tasks:**
- [ ] Identify and download 10+ real datasets
- [ ] Run all methods on each dataset
- [ ] Compare results with published findings
- [ ] Document agreement/disagreement with expert assessment
- [ ] Create case study examples

**Deliverables:**
- Real data validation report
- Case study vignettes (3-5 examples)
- Comparison table with published results

**Estimated Effort:** 24 hours

---

### 1.3 Performance Benchmarking
**Goal:** Document computational performance

**Tasks:**
- [ ] Benchmark runtime across network sizes (10-100 studies)
- [ ] Memory usage profiling
- [ ] Parallel scaling efficiency
- [ ] Identify bottlenecks
- [ ] Optimize slow functions

**Deliverables:**
- Benchmark report
- Performance plots (runtime vs network size)
- Optimization recommendations

**Estimated Effort:** 16 hours

---

## Phase 2: Complete Documentation (Weeks 5-6)

### 2.1 Roxygen2 Documentation
**Goal:** Complete all function documentation

**Tasks:**
- [ ] Review all @param tags for accuracy
- [ ] Add @examples to all exported functions
- [ ] Complete @references for all methods
- [ ] Add @seealso cross-references
- [ ] Run `devtools::check_man()` to fix warnings

**Deliverables:**
- Clean roxygen2 documentation with zero warnings

**Estimated Effort:** 12 hours

---

### 2.2 Complete Vignettes
**Goal:** Finish all planned vignettes

**Vignettes:**
1. ✅ getting_started.Rmd - Complete
2. ✅ method_comparison.Rmd - Complete (with honest status)
3. ✅ case_studies.Rmd - Complete
4. [ ] **NEW:** simulation_validation.Rmd - How to run validation
5. [ ] **NEW:** real_data_examples.Rmd - Work through real datasets
6. [ ] **NEW:** multi_arm_studies.Rmd - Multi-arm support details
7. [ ] **NEW:** faq.Rmd - Common questions and troubleshooting

**Tasks:**
- [ ] Create 4 new vignettes
- [ ] Ensure all vignettes build without errors
- [ ] Add code chunk examples that run successfully
- [ ] Include output in vignettes where appropriate

**Deliverables:**
- 7 complete vignettes

**Estimated Effort:** 20 hours

---

### 2.3 Update README and News
**Goal:** Polish public-facing documentation

**Tasks:**
- [ ] Update README with validation status (post-validation)
- [ ] Add badges (CI, coverage, version)
- [ ] Create NEWS.md documenting changes
- [ ] Add installation troubleshooting section
- [ ] Create CONTRIBUTING.md guidelines

**Deliverables:**
- Updated README.md
- NEWS.md
- CONTRIBUTING.md
- LICENSE file

**Estimated Effort:** 8 hours

---

## Phase 3: CRAN Submission Preparation (Weeks 7-8)

### 3.1 Package Structure Compliance
**Goal:** Ensure package passes R CMD CHECK

**Tasks:**
- [ ] Fix all `R CMD CHECK` warnings/errors
- [ ] Ensure all dependencies are in Imports/Suggests
- [ ] Add proper LICENSE file
- [ ] Check for namespace issues
- [ ] Verify no S3 method inconsistencies
- [ ] Ensure no unexported internal functions are documented

**CRAN Requirements Check:**
- [ ] Package name not already on CRAN
- [ ] License file present
- [ ] Description < 70 characters
- [ ] All functions documented
- [ ] No hard-coded paths
- [ ] Works on Windows, Mac, Linux
- [ ] No compilation issues

**Deliverables:**
- Package passing `R CMD CHECK --as-cran`

**Estimated Effort:** 16 hours

---

### 3.2 Continuous Integration Setup
**Goal:** Automated testing and checking

**Tasks:**
- [ ] Set up GitHub Actions CI
- [ ] Add R CMD CHECK workflow
- [ ] Add test coverage reporting
- [ ] Add lintr (code style) checks
- [ ] Add spell check for documentation

**Deliverables:**
- GitHub Actions workflows
- CI badges in README

**Estimated Effort:** 12 hours

---

### 3.3 Code Coverage
**Goal:** Document test coverage

**Tasks:**
- [ ] Run covr::package_coverage()
- [ ] Aim for >80% coverage
- [ ] Add tests for uncovered lines
- [ ] Document any intentionally untested code

**Deliverables:**
- Coverage report
- Coverage badge

**Estimated Effort:** 8 hours

---

## Phase 4: Publication Manuscript (Weeks 9-12)

### 4.1 Methods Paper
**Goal:** Publish in statistical methods journal

**Target Journals:**
- Research Synthesis Methods
- Statistics in Medicine
- Biometrical Journal
- BMC Medical Research Methodology

**Paper Structure:**
1. **Abstract** (250 words)
2. **Introduction** - Problem statement, DBT limitations
3. **Methods** - Description of 6 methods
4. **Simulation Study** - Design, results, comparison with DBT
5. **Real Data Application** - 2-3 clinical examples
6. **Discussion** - Limitations, recommendations
7. **Supplementary Materials** - Code, data, additional results

**Tasks:**
- [ ] Complete simulation results
- [ ] Draft manuscript
- [ ] Create all figures/tables
- [ ] Write supplementary materials
- [ ] Internal review
- [ ] Preprint posting (arXiv/medRxiv)
- [ ] Journal submission

**Deliverables:**
- Complete manuscript
- Supplementary materials
- Figures and tables

**Estimated Effort:** 60 hours

---

### 4.2 Software Paper Supplement
**Goal:** Software documentation for journal

**Tasks:**
- [ ] Create software paper supplement
- [ ] Document API
- [ ] Provide reproducible examples
- [ ] Package usage workflow diagrams

**Deliverables:**
- Software supplement
- API documentation
- Usage diagrams

**Estimated Effort:** 12 hours

---

## Phase 5: Advanced Features (Optional, Weeks 13+)

### 5.1 Additional Methods

**Candidate Methods:**
- [ ] Cross-design likelihood meta-analysis
- [ ] Network meta-regression for inconsistency
- [ ] Bayesian hierarchical models
- [ ] Machine learning ensemble methods
- [ ] Visual inconsistency detection tools

### 5.2 User Interface Enhancements

**Features:**
- [ ] Shiny app for interactive analysis
- [ ] HTML report generation
- [ ] Interactive network plots with inconsistency
- [ ] Export to Word/Excel

### 5.3 Performance Optimization

**Optimizations:**
- [ ] C++ integration for slow functions (Rcpp)
- [ ] Parallel processing for all methods
- [ ] Incremental bootstrap
- [ ] Cache intermediate results

---

## Phase 6: Post-Publication (Ongoing)

### 6.1 Maintenance
- [ ] Bug fixes
- [ ] User support
- [ ] Documentation updates
- [ ] CRAN updates

### 6.2 Community Building
- [ ] Respond to GitHub issues
- [ ] Add contributors
- [ ] Workshop/tutorial presentations
- [ ] Integration with other packages

---

## Timeline Summary

| Phase | Duration | Key Deliverable | Status |
|-------|----------|-----------------|--------|
| **1. Validation** | 4 weeks | Simulation & real data results | ⏳ Ready to start |
| **2. Documentation** | 2 weeks | Complete vignettes & docs | ⏳ Pending |
| **3. CRAN Prep** | 2 weeks | Passing R CMD CHECK | ⏳ Pending |
| **4. Publication** | 4 weeks | Submitted manuscript | ⏳ Pending |
| **5. Advanced** | Variable | Additional features | ⏳ Optional |
| **6. Maintenance** | Ongoing | Package support | ⏳ Pending |

**Total Core Time:** 12 weeks (~3 months)

---

## Resource Requirements

### Computational Resources
- High-performance computing for full simulation (300 × 1000 × 6 methods = 1.08M simulations)
- Estimated: 100-200 CPU hours or 20 hours on 10-core machine
- Memory: 16GB+ recommended

### Software Dependencies
- R 4.3+
- Required packages: netmeta, dplyr, ggplot2, testthat
- Suggested: rstan, boot, information, parallel
- Development: devtools, roxygen2, covr, lintr

### Personnel
- R programmer/statistician: 0.5 FTE for 3 months
- Clinical subject matter expert: Consultant for real data validation
- (Optional) Research assistant for simulation running

---

## Success Criteria

The package will be considered production-ready when:

- [ ] All 6 methods validated through simulation (Power >0.70, Type I <0.10)
- [ ] Real data validation completed on 10+ datasets
- [ ] R CMD CHECK passes with zero errors/warnings
- [ ] Test coverage >80%
- [ ] All vignettes build successfully
- [ ] Manuscript submitted to peer-reviewed journal
- [ ] CRAN submission approved

---

## Risk Assessment

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|------------|
| Simulation takes too long | Medium | High | Use cloud computing, reduce scenarios |
| Methods don't perform well | Low | High | Honest reporting, frame as exploratory |
| CRAN rejection | Low | Medium | Address policies early, get review |
| Journal rejection | Medium | High | Target multiple journals, preprint |
| Computational bugs found | Medium | Medium | Extensive testing before release |

---

## Immediate Next Steps

1. **This Week:** Run quick validation (`run_quick_validation()`)
2. **Next 2 Weeks:** Complete full simulation study
3. **Next 4 Weeks:** Complete documentation and CRAN prep
4. **Next 8 Weeks:** Draft and submit manuscript

---

*Last updated: Planning Cycle*
*Status: Ready for Execution*
