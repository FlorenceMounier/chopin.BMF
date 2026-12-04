# Summary of autumn age-zero sole-pool biometrics

Single-row descriptive summary of total length and wet mass in autumn G0
chemical sole pools.

## Usage

``` r
soles_contam_biometrics
```

## Format

A data frame with 1 rows and 6 columns.

- `median_length`:

  Median total length across autumn age-zero sole samples (cm).

- `min_length_68`:

  Minimum over pools of length_TL_cm - length_TL_cm_sd (cm); descriptive
  source-value envelope, not a CI.

- `max_length_68`:

  Maximum over pools of length_TL_cm + length_TL_cm_sd (cm).

- `median_ww`:

  Median total wet mass across autumn age-zero sole pools (g wet
  weight).

- `min_ww_68`:

  Minimum over pools of mass_tot_gww - mass_tot_gww_sd (g wet weight).

- `max_ww_68`:

  Maximum over pools of mass_tot_gww + mass_tot_gww_sd (g wet weight).

## Source

CHOPIN pipeline: `data-raw/02_CHOPIN_diet.R`; input biotic records in
the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

Length is in cm, wet mass in g. The middle columns are medians across
pools, not averages across fish. Fields ending in 68 are extrema of
source mean minus or plus a reported SD, and are not empirical quantiles
or 68-percent confidence intervals.
