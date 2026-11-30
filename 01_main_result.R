# =============================================================================
# Replication of Hamermesh & Biddle (1994), "Beauty and the Labor Market", AER
# Part (c): Main result -- Table 3, columns (i) men and (iii) women (QES 1977)
#
# Data: Wooldridge subsample of the 1977 QES ("beauty"), 1,260 workers.
#   R:   install.packages("wooldridge"); data("beauty", package = "wooldridge")
#   The script falls back to data/beauty.csv (same data) if the package is
#   missing. Run from the project root:  Rscript code/01_main_result.R
#
# Output: tables/main.tex, figures/fig1_coefplot.(pdf|png),
#         output/main_results.txt,
#         output/sessionInfo.txt
# Packages: sandwich, lmtest, ggplot2
# =============================================================================

suppressPackageStartupMessages({
  library(sandwich)
  library(lmtest)
  library(ggplot2)
})

dir.create("tables",  showWarnings = FALSE)
dir.create("figures", showWarnings = FALSE)
dir.create("output",  showWarnings = FALSE)

# --- 1. Load data -------------------------------------------------------------
if (requireNamespace("wooldridge", quietly = TRUE)) {
  data("beauty", package = "wooldridge")
  d <- beauty
} else {
  d <- read.csv("data/beauty.csv")
}
stopifnot(nrow(d) == 1260, !anyNA(d))

# --- 2. Variable construction -------------------------------------------------
# NB: in Wooldridge, looks runs 1 = homely ... 5 = strikingly handsome/beautiful
# (reverse of the paper's Table 1). belavg = looks <= 2, abvavg = looks >= 4,
# i.e. the paper's collapsing of the extreme categories into three groups.
# Education in the data is years of schooling at category midpoints
# (5, 8, 10, 12, 13, 14, 16, 17). The paper uses attainment dummies, so we
# rebuild them: high school (12), some college (13-14), college+ (16-17);
# reference = less than high school.
d$hs      <- as.integer(d$educ == 12)
d$somecol <- as.integer(d$educ %in% 13:14)
d$college <- as.integer(d$educ >= 16)
d$sex     <- factor(d$female, levels = 0:1, labels = c("Men", "Women"))

men   <- subset(d, female == 0)
women <- subset(d, female == 1)

# --- 3. Specifications --------------------------------------------------------
# (A) all controls available in the Wooldridge subset, education in years
f_A <- lwage ~ belavg + abvavg + exper + expersq + union + goodhlth + black +
  married + south + bigcity + smllcity + service + educ
# (B) as (A) but education as attainment dummies, as in the paper
f_B <- lwage ~ belavg + abvavg + exper + expersq + union + goodhlth + black +
  married + south + bigcity + smllcity + service + hs + somecol + college
# (0) no controls (raw differences), used for interpretation only
f_0 <- lwage ~ belavg + abvavg

fit <- function(f, data) {
  m  <- lm(f, data = data)
  V0 <- vcov(m)                          # conventional (as in the paper)
  V1 <- vcovHC(m, type = "HC1")          # heteroskedasticity-robust
  # joint F test of belavg = abvavg = 0 (conventional, as in the paper)
  R  <- matrix(0, 2, length(coef(m)), dimnames = list(NULL, names(coef(m))))
  R[1, "belavg"] <- 1; R[2, "abvavg"] <- 1
  b  <- R %*% coef(m)
  Fst  <- as.numeric(t(b) %*% solve(R %*% V0 %*% t(R)) %*% b) / 2
  Frob <- as.numeric(t(b) %*% solve(R %*% V1 %*% t(R)) %*% b) / 2
  list(model = m,
       b     = coef(m)[c("belavg", "abvavg")],
       se    = sqrt(diag(V0))[c("belavg", "abvavg")],
       se_r  = sqrt(diag(V1))[c("belavg", "abvavg")],
       r2    = summary(m)$r.squared,
       n     = nobs(m),
       pF    = pf(Fst,  2, m$df.residual, lower.tail = FALSE),
       pF_r  = pf(Frob, 2, m$df.residual, lower.tail = FALSE))
}

res <- list(
  men_0   = fit(f_0, men),   women_0 = fit(f_0, women),
  men_A   = fit(f_A, men),   women_A = fit(f_A, women),
  men_B   = fit(f_B, men),   women_B = fit(f_B, women)
)

# Published numbers, H&B (1994) Table 3, cols (i) and (iii)
paper <- list(
  men   = list(b = c(-0.164, 0.016), se = c(0.046, 0.033), r2 = 0.403, pF = 0.001, n = 700),
  women = list(b = c(-0.124, 0.039), se = c(0.066, 0.048), r2 = 0.330, pF = 0.069, n = 409)
)

# --- 4. Console / text output -------------------------------------------------
sink("output/main_results.txt")
cat("Replication of H&B (1994) Table 3 -- Wooldridge 'beauty' data\n\n")
for (nm in names(res)) {
  r <- res[[nm]]
  cat(sprintf("%-8s belavg %7.3f (%5.3f) [%5.3f]  abvavg %7.3f (%5.3f) [%5.3f]  R2 %.3f  pF %.4f  pF_rob %.4f  N %d\n",
              nm, r$b[1], r$se[1], r$se_r[1], r$b[2], r$se[2], r$se_r[2],
              r$r2, r$pF, r$pF_r, r$n))
}
cat("\nPercent effects 100*(exp(b)-1), spec B:\n")
for (g in c("men_B", "women_B"))
  cat(g, ":", round(100 * (exp(res[[g]]$b) - 1), 1), "\n")
cat("\nFull output, spec B (men):\n");   print(summary(res$men_B$model))
cat("\nFull output, spec B (women):\n"); print(summary(res$women_B$model))
cat("\nLooks distribution (%), by sex:\n")
print(round(100 * prop.table(table(d$looks, d$sex), 2), 1))
sink()

# --- 5. LaTeX table -----------------------------------------------------------
stars <- function(b, se) {
  p <- 2 * pnorm(-abs(b / se))
  ifelse(p < 0.01, "^{***}", ifelse(p < 0.05, "^{**}", ifelse(p < 0.1, "^{*}", "")))
}
fmt_b  <- function(b, se) sprintf("$%.3f%s$", b, stars(b, se))
fmt_se <- function(x) sprintf("(%.3f)", x)
fmt_rb <- function(x) sprintf("[%.3f]", x)

cols <- list(paper$men, res$men_A, res$men_B, paper$women, res$women_A, res$women_B)
row_b <- function(k) paste(sapply(cols, function(r) fmt_b(r$b[k], r$se[k])), collapse = " & ")
row_s <- function(k) paste(sapply(cols, function(r) fmt_se(r$se[k])), collapse = " & ")
row_r <- function(k) paste(sapply(cols, function(r)
  if (is.null(r$se_r)) "" else fmt_rb(r$se_r[k])), collapse = " & ")

tex <- c(
  "\\begin{tabular}{@{}lcccccc@{}}",
  "\\toprule",
  " & \\multicolumn{3}{c}{Men} & \\multicolumn{3}{c}{Women} \\\\",
  "\\cmidrule(lr){2-4}\\cmidrule(l){5-7}",
  " & H\\&B (i) & (1) & (2) & H\\&B (iii) & (3) & (4) \\\\",
  "\\midrule",
  paste0("Below average looks & ", row_b(1), " \\\\"),
  paste0(" & ", row_s(1), " \\\\"),
  paste0(" & ", row_r(1), " \\\\"),
  paste0("Above average looks & ", row_b(2), " \\\\"),
  paste0(" & ", row_s(2), " \\\\"),
  paste0(" & ", row_r(2), " \\\\"),
  "\\midrule",
  "Education & dummies & years & dummies & dummies & years & dummies \\\\",
  "Tenure, plant size, full industry & yes & no & no & yes & no & no \\\\",
  paste0("$p$-value, joint $F$ test & ",
         paste(sapply(cols, function(r) sprintf("%.3f", r$pF)), collapse = " & "), " \\\\"),
  paste0("$R^2$ & ",
         paste(sapply(cols, function(r) sprintf("%.3f", r$r2)), collapse = " & "), " \\\\"),
  paste0("$N$ & ",
         paste(sapply(cols, function(r) format(r$n, big.mark = ",")), collapse = " & "), " \\\\"),
  "\\bottomrule",
  "\\end{tabular}"
)
writeLines(tex, "tables/main.tex")

# --- 6. Figure 1: coefficient plot, paper vs. replication ---------------------
mk <- function(src, sex, r) data.frame(
  source = src, sex = sex, term = c("Below average", "Above average"),
  b = r$b, lo = r$b - 1.96 * r$se, hi = r$b + 1.96 * r$se)
cp <- rbind(
  mk("H&B (1994), Table 3", "Men",   paper$men),
  mk("Replication, col. (2)", "Men",   res$men_B),
  mk("H&B (1994), Table 3", "Women", paper$women),
  mk("Replication, col. (4)", "Women", res$women_B))
cp$source <- ifelse(grepl("H&B", cp$source), "Hamermesh & Biddle (1994)", "Our replication")
cp$term   <- factor(cp$term, levels = c("Below average", "Above average"))
cp$pct    <- sprintf("%+.1f%%", 100 * (exp(cp$b) - 1))

g1 <- ggplot(cp, aes(x = term, y = b, colour = source)) +
  geom_hline(yintercept = 0, colour = "grey50", linewidth = 0.4) +
  geom_pointrange(aes(ymin = lo, ymax = hi),
                  position = position_dodge(width = 0.62), size = 0.4) +
  geom_text(aes(label = pct, y = hi), position = position_dodge(width = 0.62),
            vjust = -0.6, size = 2.8, show.legend = FALSE) +
  facet_wrap(~ sex) +
  scale_colour_manual(values = c("grey35", "#1f5fa8"), name = NULL) +
  scale_y_continuous(expand = expansion(mult = c(0.05, 0.12))) +
  labs(x = NULL,
       y = "Effect on log hourly earnings\n(relative to average looks)") +
  theme_bw(base_size = 11) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank(),
        strip.background = element_rect(fill = "grey95"))
ggsave("figures/fig1_coefplot.pdf", g1, width = 7, height = 3.8)
ggsave("figures/fig1_coefplot.png", g1, width = 7, height = 3.8, dpi = 300)


writeLines(capture.output(sessionInfo()), "output/sessionInfo.txt")
cat("Done.\n")
