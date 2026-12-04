# Prepared age-zero sole chemical observations

Long-format concentrations in chemical pools of age-zero Solea solea
selected for the configured season, before filtering chemical compounds
for BMF eligibility.

## Usage

``` r
sole
```

## Format

A data frame with 510 rows and 15 columns.

- `sample_id`:

  Biological sample or pool identifier from the source chemical dataset.

- `compartment`:

  Biological compartment, Sole or Prey.

- `group`:

  Chemical fitting stratum: sole group or chemically analysed prey
  species.

- `species`:

  Scientific name/identifier of the chemically analysed organism (not
  necessarily an observed stomach-prey identification).

- `taxa`:

  Broad source taxonomy grouping, used to assign prey phyla
  (Polychaetes, Crustaceans or Bivalves).

- `feeding_mode`:

  Source ecological feeding-mode category when available; may be missing
  for soles.

- `dry_fraction`:

  Dry matter percentage from the source biometrics (source field named
  \*\_percent); recorded as provided, not assumed a 0-to-1 fraction.

- `lipid_fraction`:

  Total lipid content in percent dry weight from the source field
  lip_dw_percent; despite the name, not assumed a 0-to-1 fraction.

- `family`:

  Chemical family (PCB, HBCDD or PFAS).

- `compound`:

  Compound identifier combining chemical name and analytical
  mass-normalisation suffix.

- `compound_name`:

  Chemical identifier as used in the CHOPIN analytical pipeline.

- `unit`:

  Concentration mass-normalisation: ng_glw means ng per g total lipid
  weight for PCB and HBCDD; ng_gdw means ng per g dry weight for PFAS.
  The audit table may instead spell out the full unit.

- `concentration`:

  Measured or source-prepared concentration in the unit field; censored
  records follow the family-specific source encoding.

- `censored`:

  Logical flag: TRUE if the analytical observation is left-censored at
  its LOQ.

- `loq`:

  Limit of quantification (same units as concentration), recorded as 0
  for uncensored PCB and HBCDD in the preparation.

## Source

CHOPIN pipeline: `data-raw/01_CHOPIN_contamination_gamma.R`; input
biotic records in the `chopin.data` R package, plus literature-derived
mass references where relevant.

## Details

One row per sole pool and analyte. Columns retain sample ID, organism,
chemical family, mass normalisation, censoring and LOQ status. PCB and
HBCDD concentrations are ng/g lipid weight; PFAS are ng/g dry weight.
Dry and lipid fields originate from the percent-based source variables
dry_content_percent and lip_dw_percent, despite having fraction in their
column names. These are chemical sample pools, not individual fish.
