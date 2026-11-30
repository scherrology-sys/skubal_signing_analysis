# The $450 Million Question
### Player Projection, Contract Valuation and Decision Analysis

*What would the Toronto Blue Jays have needed to believe about Tarik Skubal to justify matching the Mets' $450 million offer?*

An independent baseball analytics project by Evan Scherr examining how player performance projections, career uncertainty, financial assumptions and organizational risk tolerance influence long-term player acquisition decisions.

## Interactive Research Report

[Explore the interactive research report](index.html)

The report includes an interactive contract valuation calculator for evaluating alternative production forecasts, contract lengths, dollar-per-WAR assumptions and organizational risk preferences.

## Key Findings

- **Player projection:** Calibrating persistent pitching effectiveness to ZiPS increased the modeled nine-year reservation price from $174 million to $341 million.
- **Economic sensitivity:** Across 240 economic scenarios per projection, the historical model and published ZiPS projection produced nonoverlapping break-even dollar-per-WAR ranges.
- **Risk tolerance:** Requiring a 75% probability of breaking even reduced the eight-year ZiPS-calibrated reservation price by approximately $122 million relative to an expected-value decision.
- **Contract structure:** Aligning internal and market valuations reversed the estimated economic benefit of a player opt-out from positive $30.8 million to negative $22.9 million.
- **Information value:** Perfect information about persistent pitching effectiveness was worth approximately $19–21 million near the respective modeled reservation prices.

## Research Methodology

| Component | Methodology |
|---|---|
| Historical cohort | 62 comparable MLB pitchers |
| Career participation | Bias-reduced logistic regression |
| Return after absence | Conditional probability modeling |
| Workload | Conditional regression and residual resampling |
| Pitching effectiveness | Weighted mixed-effects regression |
| Model validation | Leave-one-pitcher-out cross-validation |
| Parameter uncertainty | Pitcher-level bootstrap |
| Career uncertainty | Monte Carlo simulation |
| Contract valuation | Discounted cash flow analysis |
| Decision analysis | Probability-constrained valuation and expected value of information |

Each final probabilistic projection incorporates 199,600 simulated career trajectories across 998 bootstrap parameter specifications. The framework distinguishes uncertainty in estimated model parameters from uncertainty in future player outcomes.

## R Implementation

[View the research code](skubal_research.R)

The public R implementation demonstrates modular statistical estimation, bias-reduced participation modeling, dynamic career-state simulation, persistent player-level effectiveness, common random numbers for paired comparisons, bootstrap-based uncertainty propagation, discounted valuation and automated output generation.

The modeling architecture separates player production from financial valuation, allowing alternative projection assumptions to be evaluated independently of contract economics.

## Repository

| File | Description |
|---|---|
| `index.html` | Interactive research report |
| `skubal_research.R` | Statistical modeling, simulation and valuation |
| `METHODOLOGY.md` | Technical methodology and limitations |
| `data.js` | Research summary data |
| `valuation.js` | Browser-based valuation functions |

## Running the Research Code

Required R packages:

```r
install.packages(c("dplyr", "tibble", "lme4", "brglm2"))
```

Load the research functions:

```r
source("skubal_research.R")
```

Execute the projection pipeline with compatible bootstrap specifications:

```bash
Rscript --vanilla skubal_research.R bootstrap_list.rds outputs
```

The runner requires `bootstrap_list.rds`, containing the 998 retained fitted specifications. The locally validated release includes this file; redistribution of its empirical residual pools must be confirmed before public upload. The default projection seed is 20271900. The runner can also be called from R with `run_research(readRDS("bootstrap_list.rds"), "outputs")`.

## Implementation verification

The November 30, 2026 release passed 12/12 publication checks, 200/200 paired career comparisons against the preserved reconstructed engine, and 28/28 financial comparisons against the saved R3b and R2 projections (199,600 careers each). The maximum monetary difference was $0.0000000596. A clean Windows R 4.6.1 session generated 100 careers per model from five retained specifications and verified all four output files and the serialized WAR paths. The complete 399,200 careers were not regenerated in this test.

The public runner reproduces the baseline simulation workflow from fitted inputs, not the complete historical extraction, fitting, validation, ZiPS calibration, opt-out or information-value workflow. Historical validation preceded the final participation bias-reduction adjustment; residual underdispersion remains.

## Supporting release files

The local validated release contains `Fitted_Parameter_Estimates.csv`, `Bootstrap_Manifest.csv`, `Simulation_Configuration.R`, `Reference_Valuations.csv`, `Public_Engine_Reconciliation.csv`, `Financial_Reconciliation.csv`, `Public_Pipeline_Test_Log.txt`, `Publication_Validation.csv`, `Release_File_Inventory.csv`, the R script and the fitted bootstrap RDS. The manifest contains 62,000 resampling records; the parameter table contains 48 entries, including structural zeros. Publish the supporting files only after checking redistribution permissions for source-derived data.

## Data Sources

- [FanGraphs](https://www.fangraphs.com/)
- [FanGraphs ZiPS Projections](https://blogs.fangraphs.com/mets-make-tarik-skubal-rich-beyond-the-dreams-of-avarice/)
- [Associated Press Contract Reporting](https://abcnews.com/Sports/wireStory/tarik-skubal-agrees-record-450-million-9-year-138364810)

## Research Objective

The objective is not to establish a single correct valuation of Tarik Skubal. It is to understand which assumptions drive differences in valuation, quantify the consequences of those differences and identify where additional information could improve player acquisition decisions.

The broader analytical framework is designed to support research into player projection, roster construction, contract negotiation and organizational decision-making under uncertainty.

## Author

Evan Scherr

Independent research in statistical modeling, predictive analytics and data-informed decision-making.

This project is not affiliated with Major League Baseball, the Toronto Blue Jays or the New York Mets.
