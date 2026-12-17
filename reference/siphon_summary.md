# Compound-level sensitivity to bivalve siphon mass correction

Compound-specific extrema and fold ranges of the biomass-weighted
gamma-MLE BMF over alternative bivalve siphon correction factors.

## Usage

``` r
siphon_summary
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `family`:

  Chemical family (PCB, HBCDD or PFAS).

- `compound_name`:

  Chemical identifier as used in the CHOPIN analytical pipeline.

- `unit`:

  Concentration mass-normalisation: ng_glw means ng per g total lipid
  weight for PCB and HBCDD; ng_gdw means ng per g dry weight for PFAS.
  The audit table may instead spell out the full unit.

- `bmf_min`:

  Smallest finite BMF across the scenarios represented (dimensionless).

- `bmf_max`:

  Largest finite BMF across the scenarios represented (dimensionless).

- `max_abs_delta_pct`:

  Largest absolute percent difference in BMF relative to the reference
  siphon correction.

- `fold_range`:

  Largest BMF divided by smallest strictly positive BMF in the scenario
  grid (dimensionless).

- `S_siphon`:

  log2(fold_range), dimensionless sensitivity to the siphon correction
  factor.

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

Minimum and maximum are observed over the factor grid (0.02 to 0.05,
including 0.0375), not a confidence or credible interval. fold_range =
bmf_max / bmf_min where the denominator is positive; S_siphon =
log2(fold_range). max_abs_delta_pct is the largest absolute percentage
change from the reference factor.
