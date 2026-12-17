# Aggregated candidate prey-mass references by taxonomic match

Reference-mass lookup summary for each stomach-content taxon, before
applying the bivalve siphon correction.

## Usage

``` r
mass_stats_matches
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `observed_species`:

  Scientific taxon identified in the juvenile-sole stomach-content
  dataset.

- `n_species`:

  Number of candidate reference species selected at the most specific
  available shared taxonomic rank.

- `mass_median`:

  Median of the candidate reference-species median individual masses (mg
  AFDW, before siphon correction).

- `mass_minq25`:

  Minimum of the candidate reference-species Q25 masses (mg AFDW, before
  siphon correction).

- `mass_maxq75`:

  Maximum of the candidate reference-species Q75 masses (mg AFDW, before
  siphon correction).

- `source`:

  Name(s) of the literature or package source(s) used for individual
  prey masses.

- `mass_iqr`:

  Difference mass_maxq75 - mass_minq25 (mg AFDW); cross-reference
  spread, not necessarily an empirical IQR.

- `mass_iqr_rel`:

  mass_iqr / mass_median for taxonomic matches based on at least two
  candidate reference species (dimensionless).

- `mass_match_quality`:

  Categorical descriptor of mass-evidence strength and between-candidate
  spread.

- `shared_rank`:

  Deepest shared taxonomic rank between stomach prey and mass reference
  candidates.

- `priority`:

  Ordered index of that shared taxonomic rank, larger indices
  representing more specific levels.

- `n_candidates`:

  Number of candidate reference taxa at the selected shared taxonomic
  rank.

- `taxonomic_matching_quality`:

  Matching-quality category based on shared taxonomic rank (Perfect,
  High, Moderate, Low, or missing).

## Source

CHOPIN pipeline: `data-raw/02_CHOPIN_diet.R`; input biotic records in
the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

The best matching taxonomic rank is chosen first. The median is formed
from candidate reference-species medians, the lower mass from the
minimum candidate Q25, and the upper mass from the maximum candidate
Q75. mass_iqr is defined operationally as mass_maxq75 - mass_minq25 and
mass_iqr_rel as that difference divided by mass_median when at least two
reference species exist. Despite the name, this need not be a classical
interquartile range of a single distribution. The quality
classifications describe reference matching and spread, not uncertainty
intervals or validation against measured stomach-prey masses.
