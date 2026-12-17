# Package imports and dplyr data-mask globals. Internal helpers are not exported.
#' @import dplyr tidyr
#' @importFrom stringr str_remove
#' @importFrom stats dgamma dlnorm median optim pgamma plnorm pnorm sd var
NULL

if (isNamespace(environment())) utils::globalVariables(c("n", "value", "species", "Phylum", "c_prey", "c_sole",
  "c_phylum", "n_species", "p_numeric", "p_biomass", "c_equal", "c_numeric",
  "c_biomass", "c_diet", "diet_method", "bmf", "unit"))

if (isNamespace(environment())) utils::globalVariables(c(".env", "class", "season", "sample_type", "species", "date",
  "dry_content_percent", "mass_dry_percent", "lip_dw_percent", "concentration_basis",
  "sample_preparation", "mass_mean_ind_gww", "mass_sum_fish_gww", "mass_pool_eviscerated_gww",
  "taxa", "feeding_mode", "family", "compound", "compound_name", "matrix", "sample_TAG",
  "compartment", "sample_id", "unit", "concentration", "loq", "censored", "estimated",
  "eligible_prey", "N_tract", "scientific_name", "Phylum", "n_fish"))
