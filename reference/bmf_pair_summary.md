# Distribution summaries of measured-prey species BMFs

Per-compound summaries of predator-to-individual-analysed-prey
concentration ratios, including median, quartiles, minima and maxima.

## Usage

``` r
bmf_pair_summary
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

- `n_species_measured`:

  Number of distinct analysed prey species with finite mean
  concentrations.

- `n_species_valid`:

  Number of distinct analysed prey species with valid finite
  predator-to-prey concentration ratios.

- `n_phyla`:

  Number of prey phyla contributing chemically determined diet
  concentrations for the compound (count).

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

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

Quantiles are computed over valid prey-species ratios with no further
weighting for the number of biological samples per prey species; the
counts describe chemical coverage and valid ratios.
