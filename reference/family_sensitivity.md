# Family-level summary of log-based diet and censoring sensitivities

Chemical-family medians of log2 sensitivity to dietary weighting and
censored-data treatment, with counts of which component dominates.

## Usage

``` r
family_sensitivity
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `family`:

  Chemical family (PCB, HBCDD or PFAS).

- `n_compounds`:

  Number of compounds included in this aggregation (count).

- `median_S_diet`:

  Median across eligible compounds of the log2 dietary-weighting
  sensitivity (dimensionless).

- `median_S_censor`:

  Median across eligible compounds of the log2 censored-data-treatment
  sensitivity (dimensionless).

- `median_S_numeric_biomass`:

  Median across eligible compounds of log2 sensitivity comparing only
  numeric and biomass diet weights.

- `n_diet_dominant`:

  Number of compounds whose log2 dietary-weighting sensitivity exceeds
  censoring sensitivity.

- `n_censor_dominant`:

  Number of compounds whose log2 censoring sensitivity exceeds
  dietary-weighting sensitivity.

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

Based only on compounds with strictly positive, finite BMF estimates in
all 12 methodological combinations. The sensitivity measures are log2
fold contrasts, dimensionless; a zero-BMF scenario is ineligible for
this log-based hierarchy. Sensitivity to numeric versus biomass
weighting excludes the equal-weighting method.
