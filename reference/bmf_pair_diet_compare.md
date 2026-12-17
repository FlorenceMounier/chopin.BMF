# Comparison of individual prey and reconstructed diet BMFs

Joins diet-based BMF estimates to the distribution of species-level
predator-to-prey ratios for each compound and censoring scenario.

## Usage

``` r
bmf_pair_diet_compare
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

- `n_phyla.x`:

  Number of chemically represented phyla in the diet-based BMF
  calculation.

- `n_species`:

  Total number of chemically characterised prey species represented in
  the diet denominator.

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

- `n_species_measured`:

  Number of distinct analysed prey species with finite mean
  concentrations.

- `n_species_valid`:

  Number of distinct analysed prey species with valid finite
  predator-to-prey concentration ratios.

- `n_phyla.y`:

  Number of phyla with valid positive-denominator prey-species ratios.

- `bmf_pair_median`:

  Median of finite species-level BMF ratios (dimensionless).

- `bmf_pair_q25`:

  First quartile of finite species-level BMF ratios (dimensionless).

- `bmf_pair_q75`:

  Third quartile of finite species-level BMF ratios (dimensionless).

- `bmf_pair_min`:

  Smallest finite species-level BMF ratio (dimensionless).

- `bmf_pair_max`:

  Largest finite species-level BMF ratio (dimensionless).

- `delta_pair_diet_pct`:

  100 \* (diet-based bmf / bmf_pair_median - 1), for positive
  species-ratio median (percent).

- `delta_pair_diet_log2`:

  log2(diet-based bmf / bmf_pair_median), for positive values
  (dimensionless).

- `diet_position`:

  Diet BMF position relative to prey-species Q25/Q75: Below Q25, Within
  IQR or Above Q75.

- `pct_pairs_below_diet`:

  Percentage of finite chemically measured prey-species ratios below the
  reconstructed diet BMF.

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

The diet BMF is compared with the median and interquartile range of
measured-prey species ratios, not with stomach observations paired to
individual prey specimens. Suffixes .x and .y preserve the original
columns from the diet BMF table and the number of phyla contributing
valid species ratios, respectively.
