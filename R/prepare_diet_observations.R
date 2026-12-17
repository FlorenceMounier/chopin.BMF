#' Select eligible autumn G0 digestive records
#'
#' Use the operational August–December window, positive prey counts, eligibility flags, non-chordate taxonomy and minimum fish occurrence.
#' Return candidates, retained observations, taxonomic exclusions and occurrence counts.
#' @noRd
prepare_diet_observations <- function(stomach, taxonomy, min_fish = 3L) {
  require_columns(stomach, c("sample_TAG", "class", "date", "N_tract", "species",
                            "eligible_prey"), "soles_stomach")
  if (!is.logical(stomach$eligible_prey)) stop("eligible_prey must be logical")
  assert_key(taxonomy, "scientific_name", "species_classif")
  candidates <- stomach |> filter(class == "G0", lubridate::month(date) %in% 8:12,
                                  eligible_prey %in% TRUE) |>
    mutate(N_tract = as.numeric(N_tract)) |> filter(is.finite(N_tract), N_tract > 0)
  counts <- candidates |> group_by(species) |> summarise(n_fish = n_distinct(sample_TAG), .groups = "drop")
  taxonomy_cols <- taxonomy |> select(scientific_name, Phylum)
  joined <- candidates |> left_join(taxonomy_cols, by = c("species" = "scientific_name"),
                                     relationship = "many-to-one")
  excluded <- joined |> filter(is.na(Phylum) | Phylum == "Chordata")
  retained <- joined |> filter(!is.na(Phylum), Phylum != "Chordata") |>
    semi_join(counts |> filter(n_fish >= min_fish), by = "species") |> select(-Phylum)
  list(candidates = candidates, retained = retained, excluded_taxonomy = excluded,
       counts = counts)
}
