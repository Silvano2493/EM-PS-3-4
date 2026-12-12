# EM-PS-3-4

Empirical Methods (UZH, HS 2026), Problem Sets 3 & 4.
Problem Set 3: replication of

> Hamermesh, D. S., & Biddle, J. E. (1994). Beauty and the labor market. *American Economic Review*, 84(5), 1174–1194.

The original authors did not publish a replication package; we did not use any code by the authors.

Problem Set 4: interactive website about the paper, live at
**https://silvano2493.github.io/EM-PS-3-4/** (source: `index.html`, a single self-contained page with no external libraries, served by GitHub Pages from the repository root).

The website shows a non-technical summary of the paper, a bar chart and a regression table of the looks effects by sex (a checkbox switches both between the raw differences and the estimates with controls), and three exam-style questions. The numbers in `index.html` are copied from `main_results.txt` (specifications 0 and B, see below).

## How to run

From the repository root:

```bash
bash run_all.sh
```

This runs the two scripts in order. All paths are relative to the repository root.

| Script | Produces | Report section |
|---|---|---|
| `01_main_result.R` | Table 1 (`main.tex`), Figure 1 (`fig1_coefplot.pdf/.png`), full regression output (`main_results.txt`) | 3 Main Result |
| `Extension.R` | Table 2: triple interactions looks × service × female (printed with `modelsummary`) | 5 Extension |

## Data

We use the `beauty` data set from Wooldridge, *Introductory Econometrics: A Modern Approach*, as distributed in the R package [`wooldridge`](https://CRAN.R-project.org/package=wooldridge): a subsample of the 1977 Quality of Employment Survey with 1,260 workers (824 men, 436 women). A copy is in `beauty.csv`; `01_main_result.R` uses the package if it is installed and the CSV otherwise. The raw data are never modified: all variable construction happens in the code.

Note: in this data set `looks` runs from 1 = homely to 5 = strikingly attractive, the reverse of the paper's Table 1. `belavg` = looks ≤ 2 and `abvavg` = looks ≥ 4.

## Files

All files are in the repository root.

```
run_all.sh              master script (runs both R scripts in order)
01_main_result.R        variable construction, regressions, Table 1, Figure 1
Extension.R             extended model with triple interactions, Table 2
beauty.csv              raw data (unmodified)
index.html              Problem Set 4 website (GitHub Pages)
```

Running `run_all.sh` creates these outputs in the repository root:

```
main.tex                Table 1
fig1_coefplot.pdf/.png  Figure 1
main_results.txt        full regression output, F tests, percentage effects
sessionInfo.txt         R and package versions used
```

## Specifications

**Replication (Table 1).** OLS of log hourly earnings on dummies for below- and above-average looks (reference: average looks), separately for men and women. Controls: experience and its square, union membership, good health, race, marital status, South, big city, small city, service industry, and education, entered as years of schooling (columns 1 and 3) or as dummies for high school, some college and college (columns 2 and 4, as in the paper). Conventional and heteroskedasticity-robust (HC1) standard errors; joint F test of both looks coefficients.

**Extension (Table 2).** Pooled OLS of log hourly earnings with `belavg × service × female` and `abvavg × service × female` (all lower-order terms included) and the same controls, education in years. HC1 standard errors.

## Software

- R 4.3.3 with `sandwich` 3.1.0, `lmtest` 0.9.40, `ggplot2` 3.4.4 (replication)
- `wooldridge` and `modelsummary` (extension)

No random numbers are used, so no seed is needed.
