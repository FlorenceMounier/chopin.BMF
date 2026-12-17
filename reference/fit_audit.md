# Gamma MLE fitting and fallback audit by analytical group

Fitting diagnostics for the gamma left-censoring model applied within
each retained compound, compartment and biological group.

## Usage

``` r
fit_audit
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

- `distribution`:

  Fitted concentration distribution (gamma in the packaged fit_audit
  object).

- `n_observations`:

  Number of analytical sample-compound records used for a
  compound-by-compartment-by-group gamma fit.

- `n_censored`:

  Number of censored analytical records.

- `n_positive_observations`:

  Number of uncensored analytical records.

- `pct_censored`:

  Percentage of censored analytical records, 100 times n_censored
  divided by n_observations.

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

- `unit`:

  Analysis concentration unit.

- `gamma_shape`:

  Gamma shape parameter (dimensionless).

- `gamma_scale`:

  Gamma scale on original concentration axis.

- `lognormal_meanlog`:

  Lognormal meanlog on original concentration axis (NA for gamma).

- `lognormal_sdlog`:

  Lognormal sdlog (NA for gamma).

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

A gamma distribution is fitted by censored-data maximum likelihood where
there are sufficient observations and uncensored values. Shape and scale
are gamma parameters, not regression coefficients. For unsuccessful
fits, censored observations receive LOQ/2. Gamma shape is dimensionless
and gamma scale is on the original analysis concentration axis.
Lognormal fields are NA in this gamma-only dataset.
imputed_concentration_min, imputed_concentration_median and
imputed_concentration_max refer to imputed censored concentrations, not
uncertainty limits.
