# Hierarchical comparison of diet- and censoring-driven BMF sensitivity

Per-compound dimensionless log2 sensitivity summaries that compare
variation across dietary weighting against variation across
left-censoring treatments.

## Usage

``` r
sensitivity_hierarchy
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `family`:

  Chemical family (PCB, HBCDD or PFAS).

- `compound_name`:

  Chemical identifier as used in the CHOPIN analytical pipeline.

- `unit`:

  Concentration mass-normalisation: ng_glw means ng per g total lipid
  weight for PCB and HBCDD; ng_gdw means ng per g dry weight for PFAS.
  The audit table may instead spell out the full unit.

- `S_diet`:

  Median across censoring treatments of log2(max/min BMF) across diet
  weighting methods, for positive BMFs.

- `S_diet_max`:

  Maximum across censoring treatments of the within-treatment log2
  dietary sensitivity.

- `S_censor`:

  Median across diet weightings of log2(max/min BMF) across censoring
  treatments, for positive BMFs.

- `S_censor_max`:

  Maximum across diet weightings of the within-weighting log2 censoring
  sensitivity.

- `censor_max`:

  Largest censored-observation percentage among sole and prey
  compartments (percentage points).

- `dominant_source`:

  Whether diet weighting, censoring treatment, or neither produced the
  larger median log2 sensitivity.

- `fold_diet`:

  2 raised to S_diet, a multiplicative fold range (dimensionless).

- `fold_censor`:

  2 raised to S_censor, a multiplicative fold range (dimensionless).

- `delta_S`:

  S_diet - S_censor (log2 units).

- `S_numeric_biomass`:

  Median across censoring scenarios of log2(max/min BMF) comparing
  numeric versus biomass weighting only.

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

Only compounds with 12 finite strictly positive BMF estimates across
four censoring treatments and three dietary methods are included. For
each censoring scenario, S_diet is log2(max BMF/min BMF) across equal,
numeric and biomass methods, then summarised as its median across
censoring treatments; S_diet_max is the maximum across these treatments.
Similarly, S_censor is the median across dietary methods of log2(max
BMF/min BMF) across censoring treatments; S_censor_max is the
corresponding maximum. delta_S = S_diet - S_censor. fold_diet =
2^S_diet, fold_censor = 2^S_censor. S_numeric_biomass uses only those
two dietary methods.
