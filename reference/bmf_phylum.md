# Chemically reconstructed prey concentrations by phylum

Phylum-level prey-chemistry means and stomach-derived weights used to
compute diet-based BMF estimates.

## Usage

``` r
bmf_phylum
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `scenario`:

  Treatment of censored concentrations: zero, loq_half, loq or mle
  (gamma maximum likelihood with possible LOQ/2 fallback).

- `family`:

  Chemical family (PCB, HBCDD or PFAS).

- `compound_name`:

  Chemical identifier as used in the CHOPIN analytical pipeline.

- `unit`:

  Concentration mass-normalisation: ng_glw means ng per g total lipid
  weight for PCB and HBCDD; ng_gdw means ng per g dry weight for PFAS.
  The audit table may instead spell out the full unit.

- `Phylum`:

  Prey phylum (typically Annelida, Arthropoda or Mollusca).

- `c_phylum`:

  Arithmetic mean of chemically measured species-level mean prey
  concentrations within the phylum, in compound-specific units.

- `n_species`:

  Number of chemically characterised species contributing to the
  unweighted within-phylum mean.

- `p_numeric`:

  Proportion of prey counts belonging to the taxon/phylum (0-1), based
  on stomach contents.

- `p_biomass`:

  Proportion of reconstructed prey biomass belonging to the taxon/phylum
  (0-1), among taxa with mass estimates.

## Source

CHOPIN pipeline: `data-raw/03_CHOPIN_BMF_gamma.R`; input biotic records
in the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

c_phylum is the simple arithmetic mean of c_prey across chemically
analysed prey species in the phylum. Each measured species contributes
equally regardless of its number of chemical pools. Numeric weights
count all retained stomach prey taxa; biomass weights use only taxa with
an available positive individual mass. Weights are renormalised across
chemically represented phyla for each compound when constructing c_diet.
