# Effects of dietary weighting on compound-specific BMF

Wide-format diet-weighting comparisons under each chemical censoring
scenario.

## Usage

``` r
bmf_effects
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

  Total number of chemically characterised prey species in represented
  phyla for the compound.

- `coverage_numeric`:

  Sum of the original numerical diet-weight proportions of chemically
  represented phyla (0-1).

- `coverage_biomass`:

  Sum of the original biomass diet-weight proportions of chemically
  represented phyla (0-1).

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

The three BMF columns share the same compound and censoring treatment.
Each delta\_\* without a pct suffix is the base-2 logarithm of the ratio
between two strictly positive BMF values; a percentage column gives the
relative change from numeric to biomass weighting. The flip flag is TRUE
only when numeric and biomass estimates fall strictly on opposite sides
of one; exact equality with one does not count as a flip.
