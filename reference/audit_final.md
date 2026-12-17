# Detailed compound-level censoring and gamma-fit audit

Audit by compound, biological compartment and analytical group,
combining the censoring inventory, selection decisions, fitted gamma
parameters and fallback diagnostics.

## Usage

``` r
audit_final
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `family`:

  Chemical family (PCB, HBCDD or PFAS).

- `compound_name`:

  Chemical identifier as used in the CHOPIN analytical pipeline.

- `compartment`:

  Biological compartment, Sole or Prey.

- `group`:

  Chemical fitting stratum: sole group or chemically analysed prey
  species.

- `n_observations`:

  Number of analytical sample-compound records for a fitting stratum.

- `n_censored`:

  Number of censored analytical records.

- `n_positive_observations`:

  Number of uncensored analytical records.

- `pct_censored`:

  Percentage of censored analytical records, 100 times n_censored
  divided by n_observations.

- `loq_min`:

  Minimum LOQ among censored records in the fitting group (same
  compound-specific concentration units).

- `loq_max`:

  Maximum LOQ among censored records in the fitting group (same
  compound-specific concentration units).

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

- `distribution`:

  Fitted concentration distribution (gamma in the packaged fit_audit
  object).

- `fit_status`:

  Status: fitted, not_needed (no censored observations),
  insufficient_data, failed or excluded, as appropriate.

- `fallback_method`:

  Alternative imputation used when maximum-likelihood fitting is not
  available (LOQ/2).

- `fit_error`:

  Diagnostic message explaining a failed/infeasible fit when applicable.

- `n_imputed`:

  Number of censored records requiring imputation in the fitting group.

- `n_imputed_mle`:

  Number of censored records imputed using successful gamma
  maximum-likelihood fitting.

- `n_imputed_loq_half`:

  Number of censored records assigned a fallback value (LOQ/2).

- `n_unresolved`:

  Number of records with non-finite imputed concentrations.

- `imputed_concentration_min`:

  Minimum imputed censored concentration (same concentration units as
  the compound).

- `imputed_concentration_median`:

  Median imputed censored concentration (same concentration units as the
  compound).

- `imputed_concentration_max`:

  Maximum imputed censored concentration (same concentration units as
  the compound).

- `mle_distribution`:

  Name of imputation distribution (gamma for included compounds).

- `gamma_shape`:

  Estimated gamma shape parameter (dimensionless), when the gamma fit
  succeeds.

- `gamma_scale`:

  Estimated gamma scale parameter (same units as compound
  concentration), when fitting succeeds.

- `unit`:

  Concentration mass-normalisation: ng_glw means ng per g total lipid
  weight for PCB and HBCDD; ng_gdw means ng per g dry weight for PFAS.
  The audit table may instead spell out the full unit.

- `fallback_reason`:

  Reason for an LOQ/2 fallback, such as insufficient data or fit
  failure.

- `log_likelihood`:

  Maximised censored log-likelihood on original concentration axis (NA
  unless fitted).

- `AIC`:

  Akaike information criterion, 4 minus twice log_likelihood for two
  parameters; compare only identical observation groups and units.

## Source

CHOPIN pipeline: `data-raw/01_CHOPIN_contamination_gamma.R`; input
biotic records in the `chopin.data` R package, plus literature-derived
mass references where relevant.

## Details

Each row corresponds to a chemical compound within a compartment and a
biological group (the sole group or an analysed prey species). The audit
starts from all prepared chemical records, including compounds later
excluded from BMF computation. A compound is excluded if it is missing
from a biological compartment or, for PCB and PFAS, at least 80 percent
of observations in either compartment are censored. HBCDD isomers are an
explicit exploratory exception to the 80 percent censoring rule. Gamma
parameters are reported only when fitting succeeds; censored values
otherwise receive the predefined LOQ/2 fallback. The count and
percentage variables are based on analytical records, not independent
fish.
