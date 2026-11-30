# Research methodology

Technical companion to *The $450 Million Question*.

## Historical data

FanGraphs pitcher seasons, 2000–2026. The cohort includes 62 age-29 origins (2002–2017) meeting at least 400 innings and eight WAR across ages 27–29. The nine-year follow-up contains 558 seasons (376 active, 182 inactive). The research records document checking all 182 inactive seasons against MLB appearance records and exact innings agreement for 356 seasons. Inactivity and short workloads are not injury classifications. The analysis applies three 2020 rules: exclusion from workload outcomes, remapping innings when used as lagged predictors, and 162/60 scaling only for validation targets. Exact extraction dates are not preserved.

## Statistical specifications

Let $t=1,\ldots,9$ index contract seasons, $I_t$ denote innings, $W_t$ WAR, $A_t$ participation, $L$ the most recent active season, and $H$ cumulative WAR at ages 27–29 (fixed throughout simulation). Define $r_t=200W_t/I_t$ for active seasons, $z_L=(r_L-\mu_r)/s_r$, and $D_t$ as the indicator of returning after an absence. The inverse logit is $g(x)=1/(1+e^{-x})$.

### Participation and return

Following an active season:

$$\Pr(A_t=1)=g(\alpha_0+\alpha_1\mathbf{1}_{t=1}+\alpha_2 I_{t-1}/50+\alpha_3 z_{t-1}+\alpha_4 H+\alpha_5(t-1)).$$

After one inactive season:

$$\Pr(A_t=1)=g(\gamma_0+\gamma_1(t-1)).$$

After two or more consecutive absences the baseline return probability is zero; sensitivity scenarios use 0.02, 0.05 and 0.10. This is a modeling restriction, not a claim that return is impossible. The final participation fit uses mean bias reduction (`brglm2`, `AS_mean`); the return model retains maximum likelihood.

### Workload conditional on participation

Let $S_t$ indicate a short season (positive innings below 100).

$$\Pr(S_t=1\mid A_t=1)=g(\eta_0+\eta_1t+\eta_2 I_L/50+\eta_3D_t).$$

For normal workloads:

$$\log I_t^*=\lambda_0+\lambda_1t+\lambda_2\log I_L+\lambda_3D_t+u_t,$$

$$I_t=\min(251,\max(100,\exp(\log I_t^*))).$$

Short workloads resample observed positive innings below 100 jointly with their effectiveness innovations. Normal workloads resample paired centered log-innings residuals and effectiveness innovations from the same historical observation.

### Effectiveness conditional on innings

The R3b weighted mixed-effects specification is

$$r_{it}=\beta_0+\beta_1t+\beta_2\log I_{it}+\beta_3H_i+\beta_4D_{it}+b_i+\epsilon_{it}/\sqrt{I_{it}},$$

$$b_i\sim N(0,\tau^2),\qquad \operatorname{Var}(\epsilon_{it})=\sigma^2.$$

The fitted Gaussian working model uses innings weights and REML. Simulation does not draw independent Gaussian annual residuals: it resamples the paired empirical innovations, centered within workload state and, for mixed models, rescaled to the fitted residual scale. R2 removes $b_i$ and adds the last active WAR rate; R3a includes both. Annual WAR is $W_t=I_t r_t/200$.

### Selected fitted parameters

Full-cohort participation estimates (log-odds scale), before and after bias reduction:

| Term | ML | Bias reduced |
|---|---:|---:|
| Intercept | 1.32527 | 1.28638 |
| First transition | -1.41724 | -1.46443 |
| Prior innings / 50 | 0.685058 | 0.670213 |
| Standardized prior rate | 0.513726 | 0.484555 |
| Ages 27–29 WAR | 0.0397805 | 0.0382369 |
| Transition index | -0.368023 | -0.359102 |

The preceding table compares the original ML and final bias-reduced point estimates. The following recovered final estimates and percentile intervals use 998 successful pitcher-level bootstrap draws. Structural zeros are restrictions, not estimated effects.



| R3b component | Term | Estimate | 2.5% | 97.5% |
|---|---|---:|---:|---:|
| participation | (Intercept) | 1.28638 | -0.282857 | 2.90552 |
| participation | year0 | -1.46443 | -3.38229 | 0.531450 |
| participation | prev_ip_50 | 0.670213 | 0.470425 | 0.929926 |
| participation | rate_z | 0.484555 | 0.130509 | 0.914549 |
| participation | recent_war | 0.0382369 | -0.0702849 | 0.157523 |
| participation | contract_year | -0.359102 | -0.586579 | -0.187743 |
| return | (Intercept) | 1.97970 | 0.00458047 | 4.98646 |
| return | contract_year | -0.603740 | -1.43788 | -0.220183 |
| short_season | (Intercept) | 1.41699 | 0.374786 | 2.63891 |
| short_season | contract_year | 0.0465130 | -0.0608496 | 0.147486 |
| short_season | prior_ip_50 | -0.847938 | -1.15816 | -0.606962 |
| short_season | return_after_absence | 0.591464 | -0.923471 | 2.09152 |
| normal_innings | (Intercept) | 4.69532 | 4.22095 | 5.05611 |
| normal_innings | contract_year | -0.0142296 | -0.0262448 | -0.00211001 |
| normal_innings | log_last_ip | 0.107600 | 0.0406351 | 0.195796 |
| normal_innings | return_after_absence | -0.120832 | -0.382390 | 0.160469 |
| effectiveness | (Intercept) | -5.63494 | -8.14210 | -2.96647 |
| effectiveness | contract_year | -0.145302 | -0.220045 | -0.0808621 |
| effectiveness | log_ip | 1.44088 | 0.990165 | 1.90723 |
| effectiveness | recent_war | 0.127426 | 0.0116557 | 0.210300 |
| effectiveness | return_after_absence | 0.525459 | 0.0313663 | 1.27826 |
| effectiveness | last_rate_200 | 0 | 0 | 0 |
| tau | tau | 1.10050 | 0.749578 | 1.41081 |
| sigma | sigma | 14.4262 | 13.1402 | 15.5250 |

R2 estimates and intervals are included in the locally exported `Fitted_Parameter_Estimates.csv`.

### Simulation sequence

Initialize with age-29 innings of $158+2/3$, age-29 WAR of 5.2086 and ages 27–29 WAR of 17.9609 (rounded WAR inputs in the public companion). Draw one persistent effect per career. At each season: (1) draw participation conditional on absence history; (2) if inactive, record zero innings and WAR and update absence counters; (3) otherwise draw short versus normal workload; (4) sample the paired workload and effectiveness innovation; (5) calculate innings, rate and WAR; (6) update the last active state and reset absence counters. The fixed precontract WAR predictor is not updated. Common random numbers support paired structural comparisons.

## Simulation and validation

Participation and return use logistic components; workload is modeled conditional on participation, and effectiveness is expressed as WAR per 200 innings. R3b includes a persistent pitcher random effect; R2 uses lagged effectiveness. The adjusted validation target is $Y_i=\sum_{t:\,\mathrm{season}\ne2020}W_{it}+(162/60)W_{i,2020}$ for pandemic-exposed careers, compared with full simulated nine-year totals. Calendar-matched validation instead removes 2020 from both observed and simulated totals. The adjustment is an illustrative full-season equivalent, not observed WAR. The shortened season is excluded from workload fitting; its innings are remapped for lagged predictors, separately from the WAR validation adjustment. The exact lag-remapping implementation requires the original preparation code.

For predictive CDF $F$ and observed career WAR $y$, the continuous ranked probability score is

$$\operatorname{CRPS}(F,y)=E|X-y|-\tfrac12 E|X-X'|,$$

where $X,X'$ are independent draws from $F$. Lower is better. Adjusted dispersion is the ratio of simulated synthetic-cohort career-total standard deviation to the observed adjusted career-total standard deviation; values below one indicate underdispersion.

Historical replay uses 5,000 careers per comparator per candidate. Adjusted dispersion ratios are 81.6% and 85.1% for R2 and R3b. Adjusted leave-one-pitcher-out CRPS is 5.63 and 5.67 respectively; predictive superiority was not established. Validation preceded the final participation bias-reduction adjustment. Residual underdispersion remains. Final projections use 998 bootstrap specifications and 200 careers per specification. ZiPS-P calibrates persistent effectiveness to first-year ZiPS, but is not the official ZiPS predictive distribution.

### Model selection and uncertainty

R3b was selected under the prespecified identification and parsimony tie-break because the paired held-out CRPS interval included zero. R3b avoids combining a lagged outcome with a persistent pitcher random effect, as in R3a. R2 remains a structural sensitivity comparator; its marginally lower CRPS does not establish superiority. Improved replay dependence and dispersion are supporting diagnostics, not the selection rule. Historical validation is internal to the cohort and predates the final bias-reduction adjustment.

The pitcher-level bootstrap propagates parameter uncertainty; repeated conditional career simulations propagate outcome uncertainty. Equal numbers of careers per successful bootstrap draw preserve equal draw weights. Predictive intervals describe possible career outcomes, not confidence intervals for expected production. Historical underdispersion remains a limitation.

### External projection calibration

ZiPS-P shifts persistent effectiveness by approximately 2.873 WAR per 200 innings to match the published first-year ZiPS target of 5.2 WAR. Other component specifications remain fixed, although subsequent participation and workload can change endogenously. This sensitivity demonstrates the consequences of a persistent effectiveness shift within the model architecture; it does not identify the assumptions used by ZiPS. The published nine-year ZiPS trajectory is treated as deterministic, not as an established unconditional predictive mean.

## Financial assumptions

For initial WAR price $p$, annual growth $g$, discount rate $d$, guarantee $G$, horizon $T$ and upfront bonus share $q$, the standardized level-salary valuation is

$$V_j=\sum_{t=1}^T\frac{W_{jt}p(1+g)^{t-1}}{(1+d)^t},\qquad k=q+\frac{1-q}{T}\sum_{t=1}^T(1+d)^{-t}.$$

$$C=Gk,\qquad U_j=V_j-C,\qquad G_{EV}=E[V]/k.$$

The break-even initial WAR price is $pC/E[V]$ when expected production value is positive. The probability-constrained reservation price is the largest guarantee satisfying $\Pr(V\ge Gk)\ge a$, computed from the empirical survival distribution for target probability $a$. These are conditional valuations, not estimates of either club's actual willingness to pay.


Baseline: $10M initial WAR price, 3% annual growth, 5% discount, level salary, zero incremental tax and other costs. Eight-year contracts have no bonus; nine-year contracts model a 10% upfront bonus. The calculator scales saved expected-value reservation prices and empirical probability thresholds proportionally with WAR price under these fixed assumptions. No interpolation across probability targets is performed. Full ZiPS is deterministic, so probability thresholds are unavailable. Display precision reflects rounded source summaries.

The November 22 AP report described a $450M nine-year agreement, $45M bonus, $30M deferred over 2036–45 and full no-trade protection. The November 25 finalized agreement report specifies deferred bonus payments in 2037–38 and deferred salary payments in 2038–46. The study uses standardized compensation and an illustrative deferral sensitivity, not the finalized payment schedule. Neither club's actual internal valuation is inferred.

## Opt-out and information value

Opt-out exercise after year three is hypothetical and depends on modeled market value, posterior learning and exercise friction. Information value uses cross-fitted conditional estimates from simulated outcomes, not independently observed future outcomes. Population durability parameters are not individualized medical information. EVPPI is a theoretical decision value, not a recommended research budget.

## Reproducibility

The public implementation, [skubal_research.R](skubal_research.R), consolidates component estimation, bias-reduced participation modeling, career simulation and baseline discounted valuation. Saved simulation summaries support the interactive report. The previously validated standalone R valuation interface reproduced seven reference metrics in an isolated Windows R session; that result does not establish numerical parity for the consolidated script or reconstructed career engine. The consolidated implementation subsequently passed clean-session execution and targeted reconciliation tests, described below.

### Reproduction protocol

1. Obtain FanGraphs pitcher-season data for 2000–2026, retaining stable player IDs, season, age, innings and WAR. Convert baseball innings notation to true fractional innings (one out equals one-third inning).
2. Apply the age-29 origin and ages 27–29 eligibility criteria above; construct the complete nine-year panel, independently check missing appearances, and apply the documented pandemic treatment.
3. Prepare the five component datasets with the predictor definitions above and preserve matching pitcher-season keys and ordering for residual pairing. Fit the candidate models and perform leave-one-pitcher-out validation with training-only transformations and residual pools.
4. Resample whole pitchers jointly across components, assigning unique bootstrap cluster IDs to repeated pitchers. The frozen design records 1,000 attempted draws, 998 retained specifications, 200 careers per draw, and seeds 20271800 (bootstrap), 20271900 (projection), 20272000 (sensitivity). Preserve sampled IDs, draw IDs, fit status and random-number settings. The original manifest was recovered and exported locally as `Bootstrap_Manifest.csv` (62,000 records); draws 758 and 825 were excluded. Seeds alone do not recover the manifest.
5. Apply mean bias reduction to participation within the retained draws, preserving the other fitted components. Export a compatible RDS list for the public runner and execute the command below. The corrected companion runner defaults to 20271900; exact original projection RNG parity is not established.
6. Compare results with the saved reference summaries before interpreting the outputs. Reproduce the specialized opt-out and information-value analyses separately using their original scripts.

The protocol specifies the research stages but is not a complete executable reproduction recipe: exact extraction dates and complete original preparation and specialized analysis scripts are not supplied. The manifest and fitted bootstrap objects were recovered locally; redistribution permissions remain to be confirmed. Cross-platform portability has not been established.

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

## Final release verification (November 30, 2026)

| Check | Result |
|---|---|
| Publication checks | 12/12 |
| Paired simulation comparisons | 200/200 |
| Financial comparisons | 28/28 |
| Maximum monetary absolute error | $0.00000005960464478 |
| Bootstrap and configuration serialization | Exact equality |
| Clean-session smoke test | 100 careers per model; 1.93 seconds |
| Original script checksum | Unchanged |

The simulation comparisons used identical supplied randomness and specifications against the preserved reconstructed engine, not the overwritten original engine. Financial reconciliation used all saved R3b and R2 career paths and seven metrics for each of two contract scenarios. The smoke test used five retained specifications, 20 careers each, per model, on Windows 11 with R 4.6.1; serialized WAR paths matched returned paths exactly. No models were refitted and no full projection was regenerated. These checks establish tested implementation agreement, not universal equivalence or external predictive validity. The configuration records exact initialization; the public runner uses rounded WAR initialization and does not read the configuration automatically. The release inventory records checksums for the ten underlying release files.
