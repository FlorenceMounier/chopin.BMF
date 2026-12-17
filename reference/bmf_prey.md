# Compound concentrations and ratios for chemically analysed prey species

Chemical means by prey species, paired with the corresponding mean sole
concentration and operational concentration ratio.

## Usage

``` r
bmf_prey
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

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

Concentrations are sample-level analytical means within the same
chemical scenario and family-specific normalisation; individual prey
species are not necessarily identified among the actual stomach
contents.
