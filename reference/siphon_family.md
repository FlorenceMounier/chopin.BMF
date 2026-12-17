# Family-level summary of sensitivity to the bivalve siphon factor

Medians of compound-level fold ranges, log2 ranges and largest absolute
percentage changes under alternative bivalve siphon corrections.

## Usage

``` r
siphon_family
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `family`:

  Chemical family (PCB, HBCDD or PFAS).

- `n_compounds`:

  Number of compounds included in this aggregation (count).

- `median_fold`:

  Median compound-level fold_range across the family.

- `median_S`:

  Median compound-level S_siphon across the family (log2 units).

- `median_max_delta_pct`:

  Median compound-level largest absolute percentage difference from the
  reference siphon correction.

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

All summaries describe deterministic variation across a finite grid of
correction factors, not statistical variability. Fold and log2 measures
are dimensionless; median_max_delta_pct is a percentage.
