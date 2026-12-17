# Stomach prey counts, imputed masses and reconstructed contributions

Prey-taxon-level summary of occurrence counts, literature-derived
individual masses, inferred prey biomass and proportions of the
reconstructed juvenile-sole diet.

## Usage

``` r
mass_review
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `observed_species`:

  Scientific taxon identified in the juvenile-sole stomach-content
  dataset.

- `n_prey`:

  Total counted stomach prey individuals across retained age-zero soles,
  or an aggregate of those counts.

- `n_fish`:

  Number of distinct sole stomach samples in which the prey taxon was
  recorded.

- `Phylum`:

  Prey phylum (typically Annelida, Arthropoda or Mollusca).

- `mass_median`:

  Reference individual prey mass estimate (mg ash-free dry weight,
  AFDW): median candidate median, corrected for bivalve siphon when
  applicable.

- `mass_q25`:

  Lower alternative individual mass estimate (mg AFDW), based on the
  candidate-reference Q25 envelope.

- `mass_q75`:

  Upper alternative individual mass estimate (mg AFDW), based on the
  candidate-reference Q75 envelope.

- `mass_available`:

  TRUE when median, Q25 and Q75 individual masses are all finite and
  positive.

- `biomass_index`:

  n_prey \* mass_median (mg AFDW), if all three reference masses are
  available.

- `biomass_index_q25`:

  n_prey \* mass_q25 (mg AFDW), if mass_available.

- `biomass_index_q75`:

  n_prey \* mass_q75 (mg AFDW), if mass_available.

- `p_numeric`:

  Fraction of ALL stomach prey counts belonging to this prey taxon
  (0-1).

- `p_biomass`:

  Taxon biomass fraction using median mass among valid-mass prey taxa
  (0-1).

- `p_biomass_q25`:

  Taxon biomass fraction using Q25 masses simultaneously (0-1).

- `p_biomass_q75`:

  Taxon biomass fraction using Q75 masses simultaneously (0-1).

- `factor_siphon`:

  Dimensionless multiplier applied to the individual AFDW mass of
  Bivalvia; reference value is 0.0375.

- `source`:

  Name(s) of the literature or package source(s) used for individual
  prey masses.

- `mass_match_quality`:

  Categorical descriptor of mass-evidence strength and between-candidate
  spread.

- `taxonomic_matching_quality`:

  Matching-quality category based on shared taxonomic rank (Perfect,
  High, Moderate, Low, or missing).

## Source

CHOPIN pipeline: `data-raw/02_CHOPIN_diet.R`; input biotic records in
the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

n_prey is the sum of stomach N_tract prey counts across retained autumn
G0 fish; n_fish is the number of distinct sampled soles containing the
taxon. Individual mass assumptions are mg AFDW; the biomass indices
multiply mass by prey count (mg AFDW). The associated p_biomass
variables are proportions, not physical concentrations. Biomass
denominators include only taxa with positive finite mass values for all
three scenarios, whereas numeric proportions include all retained
stomach taxa.
