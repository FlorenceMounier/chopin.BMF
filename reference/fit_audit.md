# Gamma MLE fitting and fallback audit by analytical group

Fitting diagnostics for the gamma left-censoring model applied within
each retained compound, compartment and biological group.

## Usage

``` r
fit_audit
```

## Format

A data frame with 480 rows and 21 columns.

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

- `n`:

  Number of analytical sample-compound records used for a
  compound-by-compartment-by-group gamma fit.

- `n_censored`:

  Number of censored analytical records.

- `n_uncensored`:

  Number of uncensored analytical records.

- `pct_censored`:

  Percentage of censored analytical records, 100 times n_censored
  divided by n.

- `fit_status`:

  Status of likelihood optimisation: fitted, insufficient_data, failed
  or excluded, as appropriate.

- `fallback_method`:

  Alternative imputation used when maximum-likelihood fitting is not
  available (LOQ/2).

- `fit_error`:

  Diagnostic message explaining a failed/infeasible fit when applicable.

- `parameter_1`:

  First distribution parameter: gamma shape for the gamma audit
  (dimensionless).

- `parameter_2`:

  Second distribution parameter: gamma scale for the gamma audit (same
  units as concentration).

- `n_imputed`:

  Number of censored records requiring imputation in the fitting group.

- `n_imputed_mle`:

  Number of censored records imputed using successful gamma
  maximum-likelihood fitting.

- `n_imputed_fallback`:

  Number of censored records assigned a fallback value (LOQ/2).

- `n_unresolved`:

  Number of records with non-finite imputed concentrations.

- `imputed_min`:

  Minimum imputed censored concentration (same concentration units as
  the compound).

- `imputed_median`:

  Median imputed censored concentration (same concentration units as the
  compound).

- `imputed_max`:

  Maximum imputed censored concentration (same concentration units as
  the compound).

## Source

CHOPIN pipeline: `data-raw/01_CHOPIN_contamination_gamma.R`; input
biotic records in the `chopin.data` R package, plus literature-derived
mass references where relevant.

## Details

A gamma distribution is fitted by censored-data maximum likelihood where
there are sufficient observations and uncensored values. Shape and scale
are gamma parameters, not regression coefficients. For unsuccessful
fits, censored observations receive LOQ/2. Parameter_1 is gamma shape
(dimensionless); parameter_2 is gamma scale with the same concentration
units as the compound. imputed_min, imputed_median and imputed_max refer
to imputed censored concentrations, not uncertainty limits.
