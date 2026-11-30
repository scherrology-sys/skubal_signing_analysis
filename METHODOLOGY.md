# Methodology and reproducibility

## Historical data

FanGraphs pitcher seasons, 2000–2026. The cohort includes 62 age-29 origins (2002–2017) meeting at least 400 innings and eight WAR across ages 27–29. The nine-year follow-up contains 558 seasons (376 active, 182 inactive). The author reports checking all 182 inactive seasons against MLB appearance records and exact innings agreement for 356 seasons. Inactivity and short workloads are not injury classifications. The author documents three 2020 rules: exclusion from workload outcomes, remapping innings when used as lagged predictors, and 162/60 scaling only for validation targets. Exact extraction dates are not preserved.

## Simulation and validation

Participation and return use logistic components; workload is modeled conditional on participation, and effectiveness is expressed as WAR per 200 innings. R3b includes a persistent pitcher random effect; R2 uses lagged effectiveness. Historical replay uses 5,000 careers per comparator per candidate. Adjusted dispersion ratios are 81.6% and 85.1% for R2 and R3b. Adjusted leave-one-pitcher-out CRPS is 5.63 and 5.67 respectively; predictive superiority was not established. Validation preceded the final participation bias-reduction adjustment. Residual underdispersion remains. Final projections use 998 bootstrap specifications and 200 careers per specification. ZiPS-P calibrates persistent effectiveness to first-year ZiPS, but is not the official ZiPS predictive distribution.

## Financial assumptions

Baseline: $10M initial WAR price, 3% annual growth, 5% discount, level salary, zero incremental tax and other costs. Eight-year contracts have no bonus; nine-year contracts model a 10% upfront bonus. The calculator scales saved expected-value reservation prices and empirical probability thresholds proportionally with WAR price under these fixed assumptions. No interpolation across probability targets is performed. Full ZiPS is deterministic, so probability thresholds are unavailable. Display precision reflects rounded source summaries.

The November 22 AP report described a $450M nine-year agreement, $45M bonus, $30M deferred over 2036–45 and full no-trade protection. The November 25 finalized agreement report specifies deferred bonus payments in 2037–38 and deferred salary payments in 2038–46. The study uses standardized compensation and an illustrative deferral sensitivity, not the finalized payment schedule. Neither club's actual internal valuation is inferred.

## Opt-out and information value

Opt-out exercise after year three is hypothetical and depends on modeled market value, posterior learning and exercise friction. Information value uses cross-fitted conditional estimates from simulated outcomes, not independently observed future outcomes. Population durability parameters are not individualized medical information. EVPPI is a theoretical decision value, not a recommended research budget.

## Reproducibility

An earlier annotated development notebook was recovered. Final component and career functions were extracted from recorded R sessions. Saved research results and checkpoints remain; the standalone R valuation interface reproduced all seven reference metrics in an isolated Windows R session. Exact parity of the reconstructed and original career engines was not independently tested. This repository includes the web calculator, recovered R component and simulation functions, and a new batch runner and discounted valuation implementation. The latter two are not the original validated standalone valuation module. Full raw-to-result reproduction requires the historical component datasets, bias-reduced bootstrap specifications, and remaining analysis scripts. These inputs are not bundled. The extracted functions and new runner have not been executed in a clean R session. Cross-platform R portability is not established.

## Sources

- [FanGraphs historical statistics](https://www.fangraphs.com/)
- [FanGraphs ZiPS trajectory, November 22, 2026](https://blogs.fangraphs.com/mets-make-tarik-skubal-rich-beyond-the-dreams-of-avarice/)
- [Ronald Blum, Associated Press, November 22, 2026](https://abcnews.com/Sports/wireStory/tarik-skubal-agrees-record-450-million-9-year-138364810)
- [Ronald Blum, Associated Press, November 25, 2026](https://www.wcvb.com/article/tarik-skubal-new-york-mets-contract/74536446)

## R interface and provenance

`refit_simulation_specs()` takes five prepared historical component tables; it implements the pre-bias-reduction validation specification. `fit_bias_reduced_participation()` and `update_simulation_spec()` implement the subsequent participation correction. The batch runner expects an RDS list of successful draws, each with `draw_id` and `specifications` named R3b and R2. It generates 200 paired careers per draw with the recorded projection seed and saves annual WAR matrices. The initial state uses rounded published WAR inputs; exact checkpoint reconciliation requires the original initialization values. `value_careers()` implements the baseline level-payment present-value equations, not the full original valuation interface. The runner does not regenerate bootstrap manifests, historical validation scorecards, ZiPS-P calibration, opt-out or information-value results.

The earlier exploratory modules are retained separately. Their eight-year cohort and economic assumptions must not be confused with the final nine-year model.
