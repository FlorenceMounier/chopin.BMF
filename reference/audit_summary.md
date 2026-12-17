# Summary of gamma-imputation audit outcomes

Two-column key/value summary of the number and percentage of
compound-by-group gamma fits requiring substitution, succeeding or
falling back to LOQ/2.

## Usage

``` r
audit_summary
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `name`:

  Name of a summary metric or imputation fallback reason.

- `value`:

  Value of the named summary metric: a count or a percentage according
  to name.

## Source

CHOPIN pipeline: `data-raw/01_CHOPIN_contamination_gamma.R`; input
biotic records in the `chopin.data` R package, plus literature-derived
mass references where relevant.

## Details

The name column includes n_total, n_requiring_imputation, n_fitted,
n_fallback, fallback_pct_total, fallback_pct_censored, and named
fallback reasons when present. Values are counts except for variables
prefixed or suffixed with pct, which are percentages. The counting unit
is the compound-by-compartment-by-biological-group fit, not an
individual analytical observation.
