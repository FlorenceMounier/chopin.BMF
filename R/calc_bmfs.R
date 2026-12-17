#' Compute operational field-based BMFs
#'
#' Inputs contain a scenario, compound, unit and finite or missing concentrations.
#' Aggregate samples by species, give analysed species equal weight within each phylum, and apply diet weights across represented phyla.
#' Return prey, phylum and diet comparisons; coverage is the sum of represented diet weights before renormalisation.
#' This is not a reconstruction of contaminant mass per unit ingested tissue.
#' @noRd
calc_bmfs <- function(sole_data, prey_data, diet_data) {
  keys <- c("scenario", "family", "compound_name", "unit")
  check_unique(diet_data, "Phylum")
  stopifnot(all(is.finite(diet_data$p_numeric)), all(is.finite(diet_data$p_biomass)),
            all(diet_data$p_numeric >= 0), all(diet_data$p_biomass >= 0))

  sole_mean <- sole_data |>
    group_by(across(all_of(keys))) |>
    summarise(c_sole = safe_mean(value),
              n_sole = sum(is.finite(value)), .groups = "drop")

  prey_mean <- prey_data |>
    group_by(across(all_of(keys)), species, Phylum) |>
    summarise(c_prey = safe_mean(value),
              n_prey_samples = sum(is.finite(value)), .groups = "drop")

  by_prey <- prey_mean |>
    inner_join(sole_mean, by = keys, relationship = "many-to-one") |>
    mutate(bmf_prey = safe_ratio(c_sole, c_prey))

  by_phylum <- prey_mean |>
    filter(is.finite(c_prey)) |>
    group_by(across(all_of(c(keys, "Phylum")))) |>
    summarise(c_phylum = mean(c_prey),
              n_species = n_distinct(species), .groups = "drop") |>
    inner_join(diet_data, by = "Phylum", relationship = "many-to-one")

  by_compound <- by_phylum |>
    group_by(across(all_of(keys))) |>
    summarise(
      n_phyla = n_distinct(Phylum),
      n_species = sum(n_species),
      coverage_numeric = sum(p_numeric),
      coverage_biomass = sum(p_biomass),
      c_equal = mean(c_phylum),
      c_numeric = weighted_diet_mean(c_phylum, p_numeric),
      c_biomass = weighted_diet_mean(c_phylum, p_biomass),
      .groups = "drop"
    ) |>
    inner_join(sole_mean, by = keys, relationship = "one-to-one")

  comparison <- by_compound |>
    pivot_longer(c(c_equal, c_numeric, c_biomass),
                 names_to = "diet_method", values_to = "c_diet") |>
    mutate(diet_method = str_remove(diet_method, "^c_"),
           bmf = safe_ratio(c_sole, c_diet),
           threshold_above_one = if_else(is.finite(bmf), bmf > 1, NA))
  list(prey = by_prey, phylum = by_phylum, comparison = comparison)
}
