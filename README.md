# The $450 Million Question

**What would Toronto have needed to believe about Tarik Skubal to justify matching the Mets’ offer?**

Independent baseball analytics research by Evan Scherr. This interactive project examines how production forecasts, contract economics, risk tolerance and information value shape long-term player acquisition decisions.

## Explore the project

Open `index.html` in a browser, or deploy the repository through GitHub Pages. The interactive general-manager tool lets readers select a production forecast, contract length, initial WAR valuation and risk criterion.

## Key findings

- Calibrating persistent pitching effectiveness increased the modeled nine-year reservation price from $174M to $341M.
- Requiring a 75% chance of breaking even reduced the eight-year ZiPS-calibrated reservation price by $122M relative to an expected-value decision.
- Consistent internal and market pricing reversed the estimated opt-out benefit from +$30.8M to −$22.9M.
- Perfect information about persistent effectiveness was worth approximately $19–21M near the respective reservation prices, conditional on the model.

## Analytical framework

The research combines a historical cohort of 62 MLB pitchers, conditional career simulation, pitcher-level bootstrap estimation, economic valuation and decision theory. Each final probabilistic forecast contains 199,600 simulated careers across 998 parameter specifications. Historical calibration and leave-one-pitcher-out validation assess predictive behavior. See [methodology](METHODOLOGY.md) for assumptions and limitations.

## Research code

The R implementation separates component estimation, conditional career simulation and discounted contract valuation. The career simulator uses common random numbers for paired model comparisons. The browser provides a lightweight interface to the published valuation summaries.

## Repository structure

| File | Purpose |
|---|---|
| `index.html` | Interactive research narrative |
| `style.css` | Responsive presentation |
| `data.js` | Saved projection summaries and reservation thresholds |
| `valuation.js` | Summary-based contract calculations |
| `app.js` | Browser controls and charts |
| `talent-information.png` | Information-value research figure |
| `test.js` | Numerical regression tests |
| `R/component_models.R` | Historical component estimation and participation bias reduction |
| `R/career_engine.R` | Nine-year conditional career simulation and talent calibration |
| `R/run_projection.R` | Batch projection from saved bootstrap specifications |
| `R/valuation.R` | Discounted valuation of simulated WAR paths |
| `exploratory/` | Earlier pitch, ballpark and market analyses |
| `METHODOLOGY.md` | Statistical and economic documentation |

## Run locally or deploy

Open `index.html` directly. No build process, R server or API key is required. Run `node test.js` with Node.js to test the valuation functions. For GitHub Pages, upload the files to the repository root and select Settings → Pages → Deploy from a branch → main → / (root).

## Run the R projection

Install `tibble`, `dplyr`, `lme4` and `brglm2`. From the repository root, run:

```bash
Rscript R/run_projection.R bootstrap_list.rds outputs
```

The projection runner requires the saved bias-reduced bootstrap specifications described in the methodology. These inputs are not bundled.

## Sources and reproducibility

Historical data and external projections are sourced from FanGraphs; contract context comes from Associated Press reporting. The [methodology notes](METHODOLOGY.md) distinguish the estimated research models from the browser calculator and document the reproducibility scope.

## Author

Evan Scherr. Independent research, not affiliated with any MLB club or league. Generative AI assisted code development, methodological discussion and editing; the author directed the analysis and is responsible for its interpretation.
