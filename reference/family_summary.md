# Family comparisons of numeric and biomass weighting effects

Within each censoring scenario and chemical family, summarises the
magnitude and frequency of changes between numeric and biomass-based BMF
estimates.

## Usage

``` r
family_summary
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `scenario`:

  Treatment of censored concentrations: zero, loq_half, loq or mle
  (gamma maximum likelihood with possible LOQ/2 fallback).

- `family`:

  Chemical family (PCB, HBCDD or PFAS).

- `n_compounds`:

  Number of compounds included in this aggregation (count).

- `median_delta`:

  Median log2(bmf_biomass / bmf_numeric) among eligible positive ratios.

- `n_flip`:

  Number of compounds whose numeric versus biomass weights switch the
  strict BMF \> 1 classification.

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

median_delta is the median log2(bmf_biomass / bmf_numeric) over
compounds where both ratios are positive. n_flip counts compounds
crossing one strictly between numeric and biomass weighting.
