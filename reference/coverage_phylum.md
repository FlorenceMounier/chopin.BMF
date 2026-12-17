# Coverage of stomach prey by chemically characterised taxa and phylum

Abundance- and biomass-based coverage of stomach-content taxonomic
identifications by measured chemical prey taxa.

## Usage

``` r
coverage_phylum
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `Phylum`:

  Prey phylum (typically Annelida, Arthropoda or Mollusca).

- `match_class`:

  Type of stomach-prey versus chemical-prey taxon match: Direct,
  Genus-level proxy or No specific match.

- `n_prey`:

  Total counted stomach prey individuals across retained age-zero soles,
  or an aggregate of those counts.

- `biomass`:

  Summed share of reconstructed dietary prey biomass assigned to this
  group (fraction, 0-1; not mg).

- `numeric_pct_within_phylum`:

  Percent of individuals in this match class within the same phylum.

- `biomass_pct_within_phylum`:

  Percent of estimated phylum biomass in this match class.

- `numeric_pct_total`:

  Percent of all counted stomach prey individuals belonging to this
  phylum/match class.

- `biomass_pct_total`:

  Percent of the total reconstructed prey biomass assigned to this
  phylum/match class.

## Source

CHOPIN pipeline: `data-raw/02_CHOPIN_diet.R`; input biotic records in
the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

Match classes are Direct, Genus-level proxy and No specific match. The
biomass column is a proportion of the total reference diet, despite its
short name: it is not biomass in mg. Within-phylum percentages are
calculated using the sum within each phylum; total percentages are
calculated across all phyla. These matches concern chemical coverage
rather than uncertain identification of stomach prey.
