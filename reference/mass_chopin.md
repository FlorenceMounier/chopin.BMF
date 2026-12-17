# Individual prey-mass reference table after siphon adjustment

Best available individual prey ash-free dry mass estimates matched
taxonomically to stomach-content prey taxa.

## Usage

``` r
mass_chopin
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `observed_species`:

  Scientific taxon identified in the juvenile-sole stomach-content
  dataset.

- `Class`:

  Taxonomic class of the stomach prey; used particularly to identify
  Bivalvia.

- `Phylum`:

  Prey phylum (typically Annelida, Arthropoda or Mollusca).

- `n_species`:

  Number of eligible mass-reference species matched to this stomach
  taxon.

- `mass_median`:

  Reference-individual median mass (mg AFDW), multiplied by
  factor_siphon ONLY for Bivalvia.

- `mass_minq25`:

  Lowest Q25 mass among matched reference species (mg AFDW), multiplied
  by factor_siphon ONLY for Bivalvia.

- `mass_maxq75`:

  Highest Q75 mass among matched reference species (mg AFDW), multiplied
  by factor_siphon ONLY for Bivalvia.

- `source`:

  Name(s) of the literature or package source(s) used for individual
  prey masses.

- `mass_iqr`:

  mass_maxq75 - mass_minq25 BEFORE the bivalve correction (mg AFDW),
  because these quality fields were joined from mass_stats_matches.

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

- `factor_siphon`:

  Dimensionless multiplier applied to the individual AFDW mass of
  Bivalvia; reference value is 0.0375.

## Source

CHOPIN pipeline: `data-raw/02_CHOPIN_diet.R`; input biotic records in
the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

Individual masses are expressed as mg ash-free dry weight (AFDW).
Reference estimates originate from Btrait and the Gogina et al. source
workbook and may use taxonomic substitutes. mass_median is the median of
reference-species medians; mass_minq25 is the minimum reference-species
Q25 and mass_maxq75 is the maximum reference-species Q75, rather than a
statistical confidence interval. For Class Bivalvia only, all three mass
estimates are multiplied by the factor_siphon reference value of 0.0375.
The mass spread and matching-quality fields are descriptive diagnostics,
not statistical standard errors.
