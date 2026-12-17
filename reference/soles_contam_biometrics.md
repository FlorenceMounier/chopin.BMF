# Summary of autumn age-zero sole-pool biometrics

Single-row summary of individual total length and whole-fish wet mass
among fish in autumn G0 chemical sole pools.

## Usage

``` r
soles_contam_biometrics
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `n_pools`:

  Number of selected chemical pools.

- `n_individuals`:

  Number of individually measured fish forming those pools.

- `n_length`:

  Number of finite positive lengths.

- `n_mass`:

  Number of finite positive whole-fish wet masses.

- `median_length`:

  Median individual total length (cm).

- `length_q16`:

  Empirical 16th percentile of individual total lengths (cm; type 7).

- `length_q84`:

  Empirical 84th percentile of individual total lengths (cm; type 7).

- `median_ww`:

  Median individual whole-fish wet mass (g).

- `ww_q16`:

  Empirical 16th percentile of individual wet masses (g; type 7).

- `ww_q84`:

  Empirical 84th percentile of individual wet masses (g; type 7).

## Source

CHOPIN pipeline: `data-raw/02_CHOPIN_diet.R`; input biotic records in
the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

Descriptive statistics of individual fish matched to selected G0 autumn
analytical pools. The central 16th-84th percentile span is descriptive,
not a confidence interval. Chemistry remains pool-level.
