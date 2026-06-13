# Rscript truth-recovery/test-truth-recovery.R   (exit 0 = all pass)
# Light measured invariants for the nmaconsistent yardstick (netmeta is ~5s/fit,
# so nsim is small; the full grid is in harness.R / REPORT.md). Seeded.
suppressMessages(library(netmeta))

D <- c(A = 0, B = 0.4, C = 0.7, D = 1.0)
EDGES <- list(c("A","B"), c("A","C"), c("B","C"), c("B","D"), c("C","D"))
PER_EDGE <- 3

gen_network <- function(tau, incon_delta, seed) {
  set.seed(seed)
  TE <- c(); seTE <- c(); t1 <- c(); t2 <- c(); studlab <- c(); sid <- 0
  for (e in EDGES) {
    a <- e[1]; b <- e[2]
    rel <- D[[b]] - D[[a]]; if (a == "B" && b == "C") rel <- rel + incon_delta
    for (s in 1:PER_EDGE) {
      se <- runif(1, 0.12, 0.30)
      sid <- sid + 1
      TE <- c(TE, rel + rnorm(1, 0, tau) + rnorm(1, 0, se)); seTE <- c(seTE, se)
      t1 <- c(t1, b); t2 <- c(t2, a); studlab <- c(studlab, paste0("s", sid))
    }
  }
  data.frame(TE, seTE, treat1 = t1, treat2 = t2, studlab, stringsAsFactors = FALSE)
}
dbt_rate <- function(tau, delta, nsim) {
  f <- c()
  for (s in 1:nsim) {
    dat <- gen_network(tau, delta, 3000 + s)
    net <- tryCatch(suppressWarnings(netmeta(TE, seTE, treat1, treat2, studlab, data = dat,
                    sm = "MD", common = FALSE, random = TRUE)), error = function(e) NULL)
    if (is.null(net)) next
    dd <- tryCatch(decomp.design(net), error = function(e) NULL)
    if (!is.null(dd)) f <- c(f, isTRUE(dd$Q.inc.random$pval < 0.05))
  }
  mean(f)
}

ok <- TRUE
report <- function(name, cond, detail) { cat(sprintf("%-4s %s  %s\n", if (cond) "PASS" else "FAIL", name, detail)); if (!cond) ok <<- FALSE }

ti <- dbt_rate(0.0, 0.0, 18)
report("DBT global test controls type-I under consistency", ti < 0.20, sprintf("(type-I %.3f at n=18)", ti))
pw <- dbt_rate(0.0, 0.8, 18)
report("DBT power is high for a large loop-violation (delta=0.8)", pw > 0.8, sprintf("(power %.3f)", pw))
report("power exceeds type-I (detector responds to real inconsistency)", pw > ti + 0.4, sprintf("(power %.3f vs type-I %.3f)", pw, ti))

cat(if (ok) "\nAll measured invariants hold.\n" else "\nSOME INVARIANTS FAILED.\n")
quit(status = if (ok) 0 else 1)
