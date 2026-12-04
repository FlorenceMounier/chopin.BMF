# Prepared benthic prey chemical observations

Long-format benthic prey analytical concentrations, measurement
censoring indicators and detection limits from the biotic source
dataset.

## Usage

``` r
prey
```

## Format

A data frame with 2225 rows and 15 columns.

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

Each row describes a sample-compound observation for a chemically
analysed prey organism. Original family-specific mass normalisations are
retained: lipid weight for PCB/HBCDD and dry weight for PFAS. For HBCDD,
an original value is treated as an LOQ when its censored companion is
zero; for PFAS, a zero censored companion indicates non-quantification
and the supplied reference LOQ is used; PCBs are treated as uncensored
in this pipeline. This object is prepared before current BMF compound
exclusions and does not imply that every chemical will be retained.
