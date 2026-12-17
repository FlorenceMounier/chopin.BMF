# Species-level sole-to-prey concentration ratio observations

One row per compound, scenario and chemically analysed prey species,
with the corresponding sole-to-prey concentration ratio and its validity
indicator.

## Usage

``` r
bmf_pairs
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

- `species`:

  Scientific name/identifier of the chemically analysed organism (not
  necessarily an observed stomach-prey identification).

- `Phylum`:

  Prey phylum (typically Annelida, Arthropoda or Mollusca).

- `c_prey`:

  Mean chemically analysed prey-species concentration (compound-specific
  units).

- `n_prey_samples`:

  Number of prey chemical records contributing finite concentrations to
  the species mean.

- `c_sole`:

  Mean sole-pool concentration in the compound-specific unit field.

- `n_sole`:

  Number of sole chemical records with finite concentrations used for
  the mean.

- `bmf_prey`:

  Operational sole-to-species concentration ratio, c_sole / c_prey for a
  positive denominator.

- `bmf_pair`:

  Operational sole-to-species concentration ratio (same value as
  bmf_prey when valid).

- `pair_valid`:

  TRUE when the species-level ratio is finite and its denominator is
  positive.

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

Each prey species is represented by its mean analytical concentration
across samples; the sole numerator is the mean across analysed sole
pools. pair_valid identifies ratios with a positive prey denominator and
a finite result. A species here is a chemically characterised prey
taxon; these rows are not independently observed predator-prey feeding
events.
