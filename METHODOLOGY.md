# Research methodology

Technical companion to *The $450 Million Question*.

## Historical data

FanGraphs pitcher seasons, 2000–2026. The cohort includes 62 age-29 origins (2002–2017) meeting at least 400 innings and eight WAR across ages 27–29. The nine-year follow-up contains 558 seasons (376 active, 182 inactive). The research records document checking all 182 inactive seasons against MLB appearance records and exact innings agreement for 356 seasons. Inactivity and short workloads are not injury classifications. The analysis applies three 2020 rules: exclusion from workload outcomes, remapping innings when used as lagged predictors, and 162/60 scaling only for validation targets. Exact extraction dates are not preserved.

## Simulation and validation

Participation and return use logistic components; workload is modeled conditional on participation, and effectiveness is expressed as WAR per 200 innings. R3b includes a persistent pitcher random effect; R2 uses lagged effectiveness. Historical replay uses 5,000 careers per comparator per candidate. Adjusted dispersion ratios are 81.6% and 85.1% for R2 and R3b. Adjusted leave-one-pitcher-out CRPS is 5.63 and 5.67 respectively; predictive superiority was not established. Validation preceded the final participation bias-reduction adjustment. Residual underdispersion remains. Final projections use 998 bootstrap specifications and 200 careers per specification. ZiPS-P calibrates persistent effectiveness to first-year ZiPS, but is not the official ZiPS predictive distribution.

### Model selection and uncertainty

R3b was retained as the primary specification and R2 as a sensitivity comparator. R2 had marginally lower held-out CRPS, while R3b better represented historical dependence and dispersion in replay. Neither demonstrated clear predictive superiority. Historical validation is internal to the cohort and predates the final bias-reduction adjustment.

The pitcher-level bootstrap propagates parameter uncertainty; repeated conditional career simulations propagate outcome uncertainty. Equal numbers of careers per successful bootstrap draw preserve equal draw weights. Predictive intervals describe possible career outcomes, not confidence intervals for expected production. Historical underdispersion remains a limitation.

### External projection calibration

ZiPS-P shifts persistent effectiveness by approximately 2.873 WAR per 200 innings to match the published first-year ZiPS target of 5.2 WAR. Other component specifications remain fixed, although subsequent participation and workload can change endogenously. This sensitivity demonstrates the consequences of a persistent effectiveness shift within the model architecture; it does not identify the assumptions used by ZiPS. The published nine-year ZiPS trajectory is treated as deterministic, not as an established unconditional predictive mean.

## Financial assumptions

Baseline: $10M initial WAR price, 3% annual growth, 5% discount, level salary, zero incremental tax and other costs. Eight-year contracts have no bonus; nine-year contracts model a 10% upfront bonus. The calculator scales saved expected-value reservation prices and empirical probability thresholds proportionally with WAR price under these fixed assumptions. No interpolation across probability targets is performed. Full ZiPS is deterministic, so probability thresholds are unavailable. Display precision reflects rounded source summaries.

The November 22 AP report described a $450M nine-year agreement, $45M bonus, $30M deferred over 2036–45 and full no-trade protection. The November 25 finalized agreement report specifies deferred bonus payments in 2037–38 and deferred salary payments in 2038–46. The study uses standardized compensation and an illustrative deferral sensitivity, not the finalized payment schedule. Neither club's actual internal valuation is inferred.

## Opt-out and information value

Opt-out exercise after year three is hypothetical and depends on modeled market value, posterior learning and exercise friction. Information value uses cross-fitted conditional estimates from simulated outcomes, not independently observed future outcomes. Population durability parameters are not individualized medical information. EVPPI is a theoretical decision value, not a recommended research budget.

## Reproducibility

The public implementation, [skubal_research.R](skubal_research.R), consolidates component estimation, bias-reduced participation modeling, career simulation and baseline discounted valuation. Saved simulation summaries support the interactive report. The previously validated standalone R valuation interface reproduced seven reference metrics in an isolated Windows R session; that result does not establish numerical parity for the consolidated script or reconstructed career engine. The consolidated implementation has been statically reviewed but has not undergone clean-session execution testing.

Full reproduction requires the prepared historical component datasets, original initialization values, bootstrap specifications and additional analysis scripts. These inputs are not bundled. Cross-platform portability has not been established.

## Sources

- [FanGraphs historical statistics](https://www.fangraphs.com/)
- [FanGraphs ZiPS trajectory, November 22, 2026](https://blogs.fangraphs.com/mets-make-tarik-skubal-rich-beyond-the-dreams-of-avarice/)
- [Ronald Blum, Associated Press, November 22, 2026](https://abcnews.com/Sports/wireStory/tarik-skubal-agrees-record-450-million-9-year-138364810)
- [Ronald Blum, Associated Press, November 25, 2026](https://www.wcvb.com/article/tarik-skubal-new-york-mets-contract/74536446)

## Public R interface

- `refit_simulation_specs()` estimates the five historical components using the pre-bias-reduction specification.
- `fit_bias_reduced_participation()` and `update_simulation_spec()` implement the subsequent participation adjustment.
- `simulate_career_unified()` generates annual career outcomes conditional on a parameter specification and supplied random draws.
- `make_persistent_spec()` supports persistent effectiveness shifts.
- `value_careers()` computes baseline discounted production, contract cost, expected surplus, reservation price and break-even probability.
- `run_research()` generates paired R3b and R2 WAR paths using common random numbers and exports annual predictive summaries and valuation results.

The command-line runner expects an RDS list of successful bootstrap draws, each with a unique `draw_id` and `specifications` named R3b and R2. The default is 200 careers per draw. The initialization uses rounded WAR inputs. The runner evaluates illustrative eight-year $400M and nine-year $450M guarantees and does not regenerate the historical validation, bootstrap manifests, ZiPS-P calibration, opt-out or information-value analyses. Its arithmetic check is not a full model validation.

```bash
Rscript --vanilla skubal_research.R bootstrap_list.rds outputs
```

The output directory contains `war_paths.rds`, `valuation.csv`, `annual_projection.csv` and `session_info.txt`.
