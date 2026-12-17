# Numerical and biomass diet proportions by prey phylum

Aggregated stomach-derived prey abundance and estimated biomass weights
for phylum-level dietary reconstruction.

## Usage

``` r
prop_diet
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `Phylum`:

  Prey phylum (typically Annelida, Arthropoda or Mollusca).

- `p_biomass_phylum`:

  Biomass proportion of the total reconstructed diet assigned to the
  phylum using median masses (0-1).

- `p_biomass_q25_phylum`:

  Biomass proportion using all taxa Q25 mass assumptions simultaneously
  (0-1).

- `p_biomass_q75_phylum`:

  Biomass proportion using all taxa Q75 mass assumptions simultaneously
  (0-1).

- `p_numeric_phylum`:

  Numerical proportion of all stomach prey counts assigned to the phylum
  (0-1).

- `n_prey`:

  Total counted stomach prey individuals across retained age-zero soles,
  or an aggregate of those counts.

- `n_prey_with_mass`:

  Number of counted prey individuals from taxa with usable positive mass
  assumptions.

## Source

CHOPIN pipeline: `data-raw/02_CHOPIN_diet.R`; input biotic records in
the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

Numerical proportions use all retained stomach-count observations:
number in phylum divided by total prey count. Biomass proportions use
summed n_prey times estimated individual mass (mg AFDW), divided by the
summed valid biomass indices across prey taxa. Q25 and Q75 use the
corresponding mass assumptions for all taxa simultaneously. These
alternatives do not describe probabilities or confidence intervals, and
their effects on BMF need not be ordered.
