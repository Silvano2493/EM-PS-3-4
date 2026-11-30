#!/usr/bin/env bash
# Master script: reproduces every table and figure in the report from the raw data.
# Run from the repository root:  bash run_all.sh
set -euo pipefail
cd "$(dirname "$0")"

mkdir -p tables figures output

# 1. Replication: Table 1, Figure 1, full regression output (Section 3)
Rscript code/01_main_result.R

# 2. Extension: Table 2, triple interactions looks x service x female (Section 5)
#    Needs the R packages wooldridge and modelsummary; the table is printed to the viewer/console.
Rscript Extension.R
