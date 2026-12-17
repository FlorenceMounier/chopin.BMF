# Predator-to-diet BMF estimates across censoring and diet scenarios

Core dataset containing compound-specific field-based normalised
predator-to-diet concentration ratios for four censoring treatments and
three diet-weighting methods.

## Usage

``` r
bmf_compare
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

  Total number of chemically characterised prey species in represented
  phyla for the compound.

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

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

For each compound and censoring scenario, c_sole is the mean normalised
concentration across analysed sole pools. The diet denominator is a mean
of chemically analysed prey-species means within each phylum, followed
by an average across phyla. Equal weighting averages represented phyla
equally; numeric and biomass weighting use reconstructed stomach-content
proportions at phylum level, renormalised over phyla with valid chemical
data. bmf = c_sole / c_diet when c_diet is positive. Four scenarios are
zero, loq_half, loq and mle. Concentrations are ng/g lipid weight for
PCB and HBCDD and ng/g dry weight for PFAS. These are operational
normalised concentration ratios, not physically reconstructed
contaminant concentrations of a consumed meal, transfer efficiencies or
probabilities.
