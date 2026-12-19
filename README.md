# COVID-19 Data Visualization and Network Analysis in R

Shokoofeh Akbari · Biological Computing academic project, May 2020.

This repository revisits my early R coursework using a historical snapshot of reported COVID-19 counts and an illustrative directed travel network. The updated analysis aggregates provincial observations by country/date, compares cumulative counts and trajectories, and computes network centrality and community metrics.

## Run

From the repository root, install the two dependencies in R and run the script:

```r
install.packages(c("ggplot2", "igraph"))
```

```sh
Rscript analysis.R
```

Outputs are written to `output/` as PNG figures and CSV tables.

## Historical context and limitations

The original coursework is archived privately, with the portable analysis here in `analysis.R`. The available CSV is a historical copy with uncertain upstream redistribution terms, and the original travel edge list is illustrative; it does not establish infection routes. Country-level reported counts cannot establish causal effects of demographics, environment, or policy. This educational analysis is historical and has no clinical or forecasting purpose.

The original coursework cited WHO and other sources, but the precise origin and redistribution terms of the supplied case snapshot are unverified. The public version uses synthetic demonstration counts and an illustrative synthetic graph; the analysis also accepts a privately held historical snapshot of the same schema.
