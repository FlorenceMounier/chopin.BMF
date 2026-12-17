# Joined data for the diet-weighting versus censoring sensitivity analysis

Per-scenario compound-level BMF weighting effects combined with chemical
censoring percentages in sole and prey samples.

## Usage

``` r
sensitivity_data
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `scenario`:

  Treatment of censored concentrations: zero, loq_half, loq or mle
  (gamma maximum likelihood with possible LOQ/2 fallback).

- `family`:

  Chemical family (PCB, HBCDD or PFAS).

- `compound_name`:

  Chemical identifier as used in the CHOPIN analytical pipeline.

- `unit`:

  Concentration mass-normalisation: ng_glw means ng per g total lipid
  weight for PCB and HBCDD; ng_gdw means ng per g dry weight for PFAS.
  The audit table may instead spell out the full unit.

- `bmf_equal`:

  BMF with equal weights assigned to chemically represented phyla
  (dimensionless).

- `bmf_numeric`:

  BMF using relative stomach-prey numerical abundances at phylum level
  (dimensionless).

- `bmf_biomass`:

  BMF using reconstructed stomach-prey biomass proportions at phylum
  level (dimensionless).

- `delta_numeric_equal`:

  log2(bmf_numeric / bmf_equal), defined for positive BMF values
  (dimensionless).

- `delta_biomass_equal`:

  log2(bmf_biomass / bmf_equal), defined for positive BMF values
  (dimensionless).

- `delta_biomass_numeric`:

  log2(bmf_biomass / bmf_numeric), defined for positive BMF values
  (dimensionless).

- `delta_biomass_numeric_pct`:

  100 \* (bmf_biomass / bmf_numeric - 1), percent relative to numeric
  weighting.

- `flip_biomass_numeric`:

  TRUE when numeric and biomass BMFs lie strictly on opposite sides of
  one.

- `n_phyla`:

  Number of prey phyla contributing chemically determined diet
  concentrations for the compound (count).

- `n_species`:

  Number of species or references represented in the dataset-specific
  grouping (count; see Details).

- `coverage_numeric`:

  Sum of the original numerical diet-weight proportions of chemically
  represented phyla (0-1).

- `coverage_biomass`:

  Sum of the original biomass diet-weight proportions of chemically
  represented phyla (0-1).

- `prey`:

  Percentage censored in the chemically analysed prey compartment.

- `sole`:

  Percentage censored in the analysed sole compartment.

- `censor_max`:

  Largest censored-observation percentage among sole and prey
  compartments (percentage points).

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

The three weighting BMFs and their log2 contrasts are derived from
bmf_compare. The prey and sole columns are percentages of censored
observations; censor_max is their maximum. The table includes scenarios
that may produce zero BMFs; those results are subsequently excluded from
strictly positive log2-based sensitivity summaries.
