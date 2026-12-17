# Family ranges for fully eligible reference BMFs

Minimum, median and maximum reference BMF estimates by contaminant
family among compounds eligible for all 12 log-based methodological
combinations.

## Usage

``` r
bmf_family
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `family`:

  Chemical family (PCB, HBCDD or PFAS).

- `min_BMF`:

  Minimum gamma-MLE biomass-weighted reference BMF across eligible
  compounds in the family (dimensionless).

- `median_BMF`:

  Median gamma-MLE biomass-weighted reference BMF across eligible
  compounds in the family (dimensionless).

- `max_BMF`:

  Maximum gamma-MLE biomass-weighted reference BMF across eligible
  compounds in the family (dimensionless).

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

Eligibility requires 12 available and strictly positive BMF values
across four censoring by three diet-weighting scenarios. Summary
statistics are then calculated for the gamma-MLE and biomass-weighted
reference configuration. Compounds not eligible for the full log-based
sensitivity comparison, including compounds with a zero BMF under some
scenario, do not contribute to this object. Do not treat it as an
unconditional summary of every retained compound.
