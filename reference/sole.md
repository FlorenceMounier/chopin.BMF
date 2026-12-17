# Prepared age-zero sole chemical observations

Long-format concentrations in chemical pools of age-zero Solea solea
selected for the configured season, before filtering chemical compounds
for BMF eligibility.

## Usage

``` r
sole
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

One row per sole pool and analyte. Columns retain sample ID, organism,
chemical family, mass normalisation, censoring and LOQ status. PCB and
HBCDD concentrations are ng/g lipid weight; PFAS are ng/g dry weight.
Dry and lipid contents are percentages; lipid_fraction is a legacy
percentage alias. These are chemical sample pools, not individual fish.
