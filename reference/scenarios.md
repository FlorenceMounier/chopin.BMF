# Prepared concentrations under four censored-data scenarios

Sample-by-compound analytical data after compound selection and
imputation under zero, LOQ/2, LOQ and gamma-MLE scenarios.

## Usage

``` r
scenarios
```

## Format

A data frame with 1690 rows and 20 columns.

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

- `imputation_method`:

  Treatment of censored records under gamma fitting: observed, mle or
  loq_half_fallback.

- `value_zero`:

  Concentration after replacing censored observations by zero (same
  units as concentration).

- `value_loq_half`:

  Concentration after replacing censored observations by LOQ/2 (same
  units as concentration).

- `value_loq`:

  Concentration after replacing censored observations by LOQ (same units
  as concentration).

- `value_mle`:

  Concentration after gamma conditional-expectation imputation, using
  LOQ/2 when fitting fails (same units as concentration).

## Source

CHOPIN pipeline: `data-raw/01_CHOPIN_contamination_gamma.R`; input
biotic records in the `chopin.data` R package, plus literature-derived
mass references where relevant.

## Details

Each original record is retained with its censor indicator and
original/LOQ concentration. value_zero substitutes zero for censored
observations; value_loq_half substitutes LOQ/2; value_loq substitutes
LOQ; value_mle uses the gamma censored-data conditional expectation or
LOQ/2 after failed or infeasible fitting. All four value columns use the
same unit as the original concentration. For noncensored records all
scenario values equal the observed concentration. This is the principal
chemistry input to the BMF pipeline.
