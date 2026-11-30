# The $450 Million Question

Independent baseball research by Evan Scherr. A narrative and interactive exploration of the assumptions required to justify a long-term Tarik Skubal acquisition.

## Publish on GitHub Pages

1. Create a repository, then upload the contents of this folder to its root.
2. In Settings → Pages, select Deploy from a branch, `main`, `/ (root)`.
3. Open the URL GitHub provides. No R server, build process, CDN or API key is needed.

For local use, open `index.html` in a browser. All assets are local.

## Files

- `index.html`: narrative, methodology and interactive controls.
- `style.css`: responsive Blue Jays-inspired styling.
- `data.js`: rounded checkpoint summaries and saved probability thresholds, in USD millions.
- `valuation.js`: pure calculation function for the interactive offer.
- `app.js`: browser interaction and SVG charts.
- `talent-information.png`: retained research figure.
- `test.js`: numerical tests; run `node test.js`.

## Scope and provenance

The browser does not refit models or simulate careers. It uses final checkpoint summaries from Steps 54–59 and 61. The offer tool scales expected-value reservation prices and empirical probability thresholds proportionally with initial WAR price. This is valid with fixed 3% growth, 5% discount, fixed proportional salary schedule, and zero incremental tax or additional costs. The eight-year contract has no bonus; the nine-year contract has a 10% upfront bonus. No interpolation across probability targets is performed. Full ZiPS is deterministic and has no risk thresholds. Display precision is limited by rounded source summaries.

The original R development script was overwritten. This repository is a reproducible **web presentation and summary-based valuation calculator**, not an end-to-end reproduction of the statistical research. The original standalone R valuation module and simulation checkpoints are not included here; they should be added separately after author review if available. No reconstructed code is presented as original research code.

Historical source: FanGraphs pitcher seasons (2000–2026). External trajectory source recorded in checkpoint: https://blogs.fangraphs.com/mets-make-tarik-skubal-rich-beyond-the-dreams-of-avarice/ (November 22, 2026). The external article, detailed contract terms, exact extraction dates and independent appearance audit require verification before public release. The $450M contract is treated as the research benchmark. No claim is made about Toronto's actual offer or internal decision process.

AI assisted methodological discussion, R development, debugging, editorial preparation and web implementation. The author is responsible for research decisions and interpretation. Independent project; no club or league affiliation. No license is asserted for third-party material; author should choose a repository license before publication.
