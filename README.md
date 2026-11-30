# Skubal: exploratory research pipeline

Automated R workflow refactored from the recovered annotated research notebook. It covers pitch characteristics, ballpark comparisons, historical eight-year aging projections, free-agent market models and illustrative contract economics. An optional Bayesian extension is provided.

## Run

Install R (4.3 or later recommended) and the packages:

```r
install.packages(c("tidyverse", "baseballr", "lubridate", "jsonlite", "broom", "sandwich", "lmtest", "rvest"))
```

From this directory:

```sh
Rscript --vanilla run.R work all
Rscript --vanilla run.R work aging
```

The optional `bayesian` mode requires `brms` and a working Stan toolchain. It runs historical aging, economics and Bayesian analysis. Public data downloads require internet access; cached inputs are reused. Put existing season caches under `work/data` using the original filenames. Outputs include CSV tables, a session log, session information and an RData workspace. The full workflow may require substantial memory and time.

## Scope and provenance

The six numbered modules retain the recovered notebook's exploratory model specifications. The original is preserved in `archive_original.R`. This is not the final nine-year R3b simulation, bootstrap, opt-out or information-value pipeline used by the public story. The historical cohort in this version uses 2010–2026 data and eight-year outcomes. Its fixed 24.61681 WAR and Bayesian allocation are historical exploratory assumptions, not final forecasts.

Refactoring removes redundant download probes, package installation calls, hardcoded working directories and superseded exploratory code. The original undefined `rogers_model_data` prevents recovery of two roof-model blocks; these are retained in the archive but excluded from execution. The original FF-only data could not support its sinker outcome comparison, so that block is also excluded. Paired residual comparisons use complete paired observations. The free-agent table is identified by schema rather than page position. Live source changes may require updates; historical caches are not bundled.

## Validation status

Static inspection only: R is unavailable in the build environment. No model was executed, no numerical parity is claimed, and a clean-session run with the original cached data is required before labeling the pipeline tested. The runner parses selected modules before downloads and stops on execution errors. Bayesian diagnostics require substantive review before interpreting posterior results.
