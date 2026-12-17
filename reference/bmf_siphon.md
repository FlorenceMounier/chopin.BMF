# BMF sensitivity to bivalve siphon mass correction

Recomputed reference-scenario biomass-weighted BMFs for alternative
multipliers applied to bivalve individual mass estimates.

## Usage

``` r
bmf_siphon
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

- `c_sole`:

  Mean sole-pool concentration in the compound-specific unit field.

- `n_sole`:

  Number of sole chemical records with finite concentrations used for
  the mean.

- `diet_method`:

  Phylum weight model: equal, numeric (prey counts) or biomass (prey
  count times estimated individual mass).

- `c_diet`:

  Chemically reconstructed phylum-weighted diet concentration in the
  compound-specific normalisation unit (not a measured meal
  concentration).

- `bmf`:

  Dimensionless operational predator-to-diet normalised concentration
  ratio, c_sole / c_diet for a positive denominator.

- `threshold_above_one`:

  TRUE when the computed operational BMF ratio exceeds one.

- `factor_siphon`:

  Dimensionless multiplier applied to the individual AFDW mass of
  Bivalvia; reference value is 0.0375.

- `bmf_reference`:

  BMF under the reference bivalve siphon factor 0.0375 (dimensionless).

- `delta_pct`:

  100 \* (bmf / bmf_reference - 1), percent relative to the reference
  factor.

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

The factor_siphon range covers 0.02 to 0.05, with a 0.0375 reference.
The factor is applied to bivalves (Class Bivalvia), not indiscriminately
to all molluscs. delta_pct = 100 \* (bmf / bmf_reference - 1) for
positive reference BMF. These are deterministic sensitivity outcomes
rather than confidence intervals.
