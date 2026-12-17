# Supplementary table of censoring and compound retention

Compact one-row-per-compound summary of analysed records and their
censored proportions in sole and prey compartments.

## Usage

``` r
audit_supp
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `Family`:

  Chemical family (PCB, HBCDD or PFAS).

- `Compound`:

  Chemical identifier as used in the CHOPIN analytical pipeline.

- `Sole n`:

  Number of sole sample-compound observations considered for this
  compound.

- `Sole censored (%)`:

  Percentage of sole observations censored.

- `Prey n`:

  Number of benthic prey sample-compound observations considered for
  this compound.

- `Prey censored (%)`:

  Percentage of prey observations censored.

- `Excluded`:

  Selection decision rendered Yes or No according to excluded.

## Source

CHOPIN pipeline: `data-raw/01_CHOPIN_contamination_gamma.R`; input
biotic records in the `chopin.data` R package, plus literature-derived
mass references where relevant.

## Details

Counts are analytical sample-compound records. The Excluded field
reflects the eligibility decision from compound_decisions, including the
exploratory retention of HBCDD isomers.
