# Current chemical compound eligibility and censoring decisions

Selection table for PCB congeners, HBCDD isomers and PFAS compounds
based on biotic coverage and family-specific censoring rules.

## Usage

``` r
compound_decisions
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `family`:

  Chemical family (PCB, HBCDD or PFAS).

- `compound_name`:

  Chemical identifier as used in the CHOPIN analytical pipeline.

- `n_compartments`:

  Number of represented biological compartments (expected maximum: two).

- `high_censoring`:

  TRUE when at least one compartment has a censoring percentage at or
  above the configured 80-percent threshold.

- `all_censored_in_compartment`:

  TRUE when at least one represented compartment has no quantified
  observations for the compound.

- `censored_in_sole_pct`:

  Percentage censored among age-zero sole chemical pools.

- `censored_in_prey_pct`:

  Percentage censored among benthic prey chemical samples.

- `excluded`:

  TRUE when the compound is excluded from current BMF estimates under
  the selection rules.

- `exclusion_reason`:

  Human-readable reason for exclusion or retention, including the HBCDD
  exception.

- `evidence_tier`:

  Evidence designation: excluded, standard, or exploratory HBCDD
  retention due to censoring.

## Source

CHOPIN pipeline: `data-raw/01_CHOPIN_contamination_gamma.R`; input
biotic records in the `chopin.data` R package, plus literature-derived
mass references where relevant.

## Details

Exclusion requires both biological compartments; for PCB/PFAS, any
compartment with at least 80 percent censored observations triggers
exclusion. The HBCDD isomers are retained irrespective of that threshold
where both compartments are represented. A compound not present in this
table has no current decision (not assessed); its absence must not be
interpreted as retained or never quantified. The table reflects only
chemicals processed in the current analysis.
