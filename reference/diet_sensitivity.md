# Diet proportions under bivalve siphon mass assumptions

Phylum-level numerical and biomass proportions repeatedly reconstructed
at each bivalve siphon multiplier.

## Usage

``` r
diet_sensitivity
```

## Format

A data frame; dimensions depend on the regenerated analytical outputs.

- `Phylum`:

  Prey phylum (typically Annelida, Arthropoda or Mollusca).

- `p_numeric`:

  Numerical proportion of all retained stomach prey counts assigned to
  the phylum (0-1).

- `p_biomass`:

  Biomass proportion of all prey taxa with valid mass estimates at this
  siphon factor (0-1).

- `p_biomass_q25`:

  Reconstructed prey biomass proportion (0-1) using the simultaneous Q25
  mass scenario.

- `p_biomass_q75`:

  Reconstructed prey biomass proportion (0-1) using the simultaneous Q75
  mass scenario.

- `n_prey`:

  Total counted stomach prey individuals across retained age-zero soles,
  or an aggregate of those counts.

- `n_prey_with_mass`:

  Number of counted prey individuals from taxa with usable positive mass
  assumptions.

- `factor_siphon`:

  Dimensionless multiplier applied to the individual AFDW mass of
  Bivalvia; reference value is 0.0375.

## Source

CHOPIN pipeline: `data-raw/02_CHOPIN_diet.R`; input biotic records in
the `chopin.data` R package, plus literature-derived mass references
where relevant.

## Details

The bivalve-specific correction factor varies between 0.02 and 0.05
(including reference 0.0375). All prey observations contribute to
numerical proportions, but only prey taxa with all three usable positive
mass assumptions contribute to biomass indices. Q25, median and Q75
masses are propagated simultaneously across taxa and are deterministic
alternatives, not estimated confidence bounds.
