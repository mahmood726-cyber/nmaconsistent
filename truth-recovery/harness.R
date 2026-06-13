# ============================================================
# harness.R -- Truth-recovery yardstick for nmaconsistent.
#
# Known-truth network inconsistency detection: build networks that are either
# CONSISTENT (the loop obeys d_AC = d_AB + d_BC) or INCONSISTENT (a known loop-
# violation delta on the B-C design), then measure the detector's POWER (flag
# inconsistency when present) and TYPE-I (false alarms under consistency).
#
# Detector: the design-by-treatment interaction GLOBAL test (Higgins et al. 2012)
# via netmeta::decomp.design -- the standard omnibus inconsistency test the
# package wraps/benchmarks against. (The package's own novel KL method is
# EXCLUDED: it took >40 min of CPU on a single small network here, so it cannot
# be run across a simulation grid -- see REPORT. The package also fails to install
# because its NAMESPACE exports three functions that do not exist; the detection
# code must be sourced directly.)
#
# Truth-first: every number is produced from seeded simulation here.
# Run:  Rscript truth-recovery/harness.R 30
# ============================================================
suppressMessages(library(netmeta))

args <- commandArgs(TRUE)
NSIM <- if (length(args) >= 1) as.integer(args[1]) else 30

D <- c(A = 0, B = 0.4, C = 0.7, D = 1.0)
EDGES <- list(c("A","B"), c("A","C"), c("B","C"), c("B","D"), c("C","D"))
PER_EDGE <- 3

gen_network <- function(tau, incon_delta, seed) {
  set.seed(seed)
  TE <- c(); seTE <- c(); t1 <- c(); t2 <- c(); studlab <- c(); sid <- 0
  for (e in EDGES) {
    a <- e[1]; b <- e[2]
    true_rel <- D[[b]] - D[[a]]
    if (a == "B" && b == "C") true_rel <- true_rel + incon_delta
    for (s in 1:PER_EDGE) {
      se <- runif(1, 0.12, 0.30)
      y <- true_rel + rnorm(1, 0, tau) + rnorm(1, 0, se)
      sid <- sid + 1
      TE <- c(TE, y); seTE <- c(seTE, se); t1 <- c(t1, b); t2 <- c(t2, a)
      studlab <- c(studlab, paste0("s", sid))
    }
  }
  data.frame(TE, seTE, treat1 = t1, treat2 = t2, studlab, stringsAsFactors = FALSE)
}

run_cell <- function(tau, incon_delta) {
  flag <- c()
  for (s in 1:NSIM) {
    dat <- gen_network(tau, incon_delta, 3000 + s)
    net <- tryCatch(suppressWarnings(netmeta(TE, seTE, treat1, treat2, studlab,
                    data = dat, sm = "MD", common = FALSE, random = TRUE)),
                    error = function(e) NULL)
    if (is.null(net)) next
    dd <- tryCatch(decomp.design(net), error = function(e) NULL)
    if (!is.null(dd)) flag <- c(flag, isTRUE(dd$Q.inc.random$pval < 0.05))
  }
  list(rate = round(mean(flag), 3), n = length(flag))
}

cat(sprintf("\n# Truth-recovery yardstick -- nmaconsistent (design-by-treatment global test)  nsim=%d\n", NSIM))
cat("true d: A0 B0.4 C0.7 D1.0 ; inconsistency injected on the B-C design\n\n")
cells <- list(
  list(tau = 0.0,  d = 0.0, label = "consistent  (tau=0)"),
  list(tau = 0.05, d = 0.0, label = "consistent  (tau=.05)"),
  list(tau = 0.0,  d = 0.4, label = "INCONSISTENT delta=0.4"),
  list(tau = 0.05, d = 0.4, label = "INCONSISTENT delta=0.4,tau=.05"),
  list(tau = 0.0,  d = 0.8, label = "INCONSISTENT delta=0.8")
)
cat(sprintf("%-32s | %14s | %5s\n", "scenario", "DBT flag rate", "n"))
for (cl in cells) {
  r <- run_cell(cl$tau, cl$d)
  cat(sprintf("%-32s | %14.3f | %5d\n", cl$label, r$rate, r$n))
}
cat("\n(consistent rows = TYPE-I / false-alarm, should be ~0.05; INCONSISTENT rows = POWER)\n")
