# BMF classification stability across twelve methodological combinations

For each compound, counts of BMF estimates above, below or exactly at
one, with minimum, maximum and a method-dependence classification.

## Usage

``` r
bmf_threshold
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `family`:

  Chemical family (PCB, HBCDD or PFAS).

- `compound_name`:

  Chemical identifier as used in the CHOPIN analytical pipeline.

- `n_above_1`:

  Number of BMF method combinations with a ratio strictly above one.

- `n_below_1`:

  Number of BMF method combinations with a ratio strictly below one.

- `n_equal_1`:

  Number of BMF method combinations with a ratio exactly equal to one.

- `bmf_min`:

  Smallest finite BMF across the scenarios represented (dimensionless).

- `bmf_max`:

  Largest finite BMF across the scenarios represented (dimensionless).

- `flip`:

  TRUE when at least one estimate lies below and one lies above one.

- `classification`:

  Interpretation of the position of all 12 scenario BMFs relative to one
  and of completeness.

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

The 12 combinations are four treatments of left-censored concentrations
times three diet-weighting methods. The output omits scenario-level rows
and classifies results as Incomplete, Method-dependent, Always \> 1,
Always \< 1, Always = 1, or Includes BMF = 1. A value above one is an
operational concentration comparison, not proof of causal trophic
transfer.
