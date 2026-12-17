# Prepared benthic prey chemical observations

Long-format benthic prey analytical concentrations, measurement
censoring indicators and detection limits from the biotic source
dataset.

## Usage

``` r
prey
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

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

- `dry_content_percent`:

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

  Positive concentration on the analysis unit basis; left-censored
  records have NA concentration and an applicable LOQ. Missing records
  are excluded from these analysis datasets.

- `matrix`:

  Source sample matrix (sole or benthos).

- `sample_TAG`:

  Source sample identifier.

- `sample_type`:

  Analytical sample type (pool).

- `estimated`:

  Logical flag for estimated positive observations.

- `observation_status`:

  Explicit analytical status: positive, positive_estimated,
  left_censored or missing.

- `reported_value`:

  Original reported analytical value.

- `reported_unit`:

  Unit reported before normalisation.

- `concentration_source`:

  Original positive concentration, before analysis normalisation.

- `source_unit`:

  Original concentration unit.

- `loq_source_value`:

  Original LOQ before analysis normalisation.

- `loq_source`:

  Source of the limit of quantification.

- `source_sheet`:

  Workbook source sheet.

- `source_row`:

  Workbook source row.

- `censored`:

  Logical flag: TRUE if the analytical observation is left-censored at
  its LOQ.

- `loq`:

  Limit of quantification (same units as concentration), may be missing
  for uncensored observations.

- `class`:

  Sole age class; missing for benthos.

- `concentration_basis`:

  Reference biological mass for sole concentration reporting; missing
  for benthos.

- `date`:

  Sampling date reported for the analytical record.

- `lip_dw_percent`:

  Measured lipid content as percent dry weight.

- `mass_mean_ind_gww`:

  Mean individual whole-fish wet mass (g); missing for benthos.

- `mass_pool_eviscerated_gww`:

  Combined eviscerated wet mass including liver (g); missing if
  incomplete or benthos.

- `mass_sum_fish_gww`:

  Combined whole-fish wet mass (g); missing for benthos.

- `sample_preparation`:

  Biological preparation of sole sample; missing for benthos.

- `season`:

  Recorded sampling season.

- `sub_family`:

  Source chemical sub-family.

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
