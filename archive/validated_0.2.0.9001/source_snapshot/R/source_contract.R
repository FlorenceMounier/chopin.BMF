# Internal functions; only canonical chopin.data 0.1.0 long tables are accepted.
sample_keys <- c("matrix", "sample_TAG", "sample_type")
chemical_keys <- c(sample_keys, "compound")

require_columns <- function(x, cols, label) {
  miss <- setdiff(cols, names(x))
  if (length(miss)) stop(label, ": missing columns: ", paste(miss, collapse = ", "))
  invisible(TRUE)
}

assert_key <- function(x, keys, label) {
  require_columns(x, keys, label)
  if (anyNA(x[keys]) || anyDuplicated(x[keys])) stop(label, ": missing or duplicated key")
  invisible(TRUE)
}

validate_chemistry <- function(x) {
  require_columns(x, c(chemical_keys, "family", "unit", "reported_value",
    "concentration", "censored", "estimated", "loq", "loq_source",
    "source_sheet", "source_row"), "contaminant_concentrations")
  assert_key(x, chemical_keys, "chemistry")
  if (!is.logical(x$censored) || !is.logical(x$estimated) ||
      !is.numeric(x$concentration) || !is.numeric(x$loq) ||
      anyNA(x$unit) || any(x$unit != "ng_gdw")) stop("Invalid canonical types or unit")
  left <- x$censored %in% TRUE
  obs <- x$censored %in% FALSE
  missing <- is.na(x$censored)
  if (any(!is.finite(x$loq[left]) | x$loq[left] <= 0) ||
      any(!is.na(x$concentration[!obs])) ||
      any(!is.finite(x$concentration[obs]) | x$concentration[obs] <= 0) ||
      any(is.na(x$estimated[!missing])) ||
      any(x$estimated[left]) || any(!is.na(x$estimated[missing])) ||
      any(!is.na(x$reported_value[missing])) ||
      any(is.na(x$reported_value[left]) | x$reported_value[left] != 0) ||
      any(is.na(x$reported_value[obs]) | x$reported_value[obs] != x$concentration[obs]))
    stop("Invalid canonical observation status, value or censoring LOQ")
  invisible(TRUE)
}

prepare_bmf_chemistry <- function(chemistry, soles, benthos, season = "autumn") {
  validate_chemistry(chemistry)
  assert_key(soles, sample_keys, "soles_samples")
  assert_key(benthos, sample_keys, "benthos_samples")
  require_columns(soles, c("class", "season", "species", "dry_content_percent",
                           "lip_dw_percent", "concentration_basis", "sample_preparation", "date",
                           "mass_mean_ind_gww", "mass_sum_fish_gww", "mass_pool_eviscerated_gww"), "soles_samples")
  require_columns(benthos, c("species", "taxa", "feeding_mode", "mass_dry_percent",
                             "lip_dw_percent", "date", "season"), "benthos_samples")
  if (!identical(season, "autumn")) stop("Only the autumn G0 reference workflow has a validated diet.")
  meta_s <- soles |> filter(class == "G0", season == .env$season, sample_type == "pool") |>
    transmute(across(all_of(sample_keys)), species, taxa = "Sole", feeding_mode = NA_character_,
              dry_content_percent, lip_dw_percent,
              date, season, class, concentration_basis, sample_preparation,
              mass_mean_ind_gww, mass_sum_fish_gww, mass_pool_eviscerated_gww)
  meta_b <- benthos |> transmute(across(all_of(sample_keys)), species, taxa, feeding_mode,
              dry_content_percent = mass_dry_percent, lip_dw_percent, date, season)
  meta <- bind_rows(meta_s, meta_b)
  assert_key(meta, sample_keys, "selected samples")
  # sample_id is a legacy display key used in figures; restrict to the present focus.
  if (anyDuplicated(meta$sample_TAG)) stop("Non-unique legacy sample_id in focused data")
  if (nrow(anti_join(meta, chemistry, by = sample_keys))) stop("Selected sample without chemistry")
  raw <- chemistry |> semi_join(meta, by = sample_keys) |>
    left_join(meta, by = sample_keys, relationship = "many-to-one") |>
    filter(family %in% c("PCB", "HBCDD", "PFAS"),
           !(family == "PFAS" & compound %in% c("MeFOSA", "EtFOSA"))) |>
    mutate(sample_id = as.character(sample_TAG), compartment = if_else(matrix == "sole", "Sole", "Prey"),
           group = if_else(compartment == "Sole", "Solea solea", as.character(species)),
           compound_name = compound, source_unit = unit, concentration_source = concentration,
           loq_source_value = loq, lipid_fraction = lip_dw_percent,
           observation_status = case_when(is.na(censored) ~ "missing", censored ~ "left_censored",
                                          estimated ~ "positive_estimated", TRUE ~ "positive"))
  lip <- raw |> filter(family != "PFAS")
  usable <- !is.na(lip$censored)
  if (any(!is.finite(lip$lip_dw_percent[usable]) | lip$lip_dw_percent[usable] <= 0 |
          lip$lip_dw_percent[usable] > 100)) stop("Missing/invalid lipid normalization for available observation")
  lip <- chopin.data::convert_conc_long(lip, "lip_dw_percent", target_unit = "ng_glw", operation = "divide")
  pf <- raw |> filter(family == "PFAS") |> mutate(reported_unit = unit)
  all <- bind_rows(lip, pf) |> mutate(compound = paste0(compound_name, "_", unit)) |>
    arrange(compartment, sample_id, family, compound_name)
  assert_key(all, c(sample_keys, "compound_name"), "prepared chemistry")
  available <- all |> filter(!is.na(censored))
  list(all = all, available = available, metadata = meta)
}

# Exact shared inclusion for the diet and its inventory. Date-derived season is
# operational and must not be interpreted as a recorded campaign.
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

summarise_g0_biometrics <- function(soles, biometrics, season = "autumn") {
  require_columns(soles, c("sample_TAG", "season", "class", "sample_type"), "sole metadata")
  require_columns(biometrics, c("sample_TAG", "fish_TAG", "season", "length_TL_cm",
                                  "mass_tot_gww"), "individual biometrics")
  pools <- soles[soles$class == "G0" & soles$season == season &
                   soles$sample_type == "pool", c("sample_TAG", "season")]
  assert_key(pools, c("sample_TAG", "season"), "selected pools")
  individuals <- semi_join(biometrics, pools, by = c("sample_TAG", "season"))
  assert_key(individuals, c("fish_TAG"), "selected individual biometrics")
  if (!nrow(individuals) || nrow(anti_join(pools, individuals,
      by = c("sample_TAG", "season")))) stop("Missing selected pool biometrics")
  lengths <- individuals$length_TL_cm
  mass <- individuals$mass_tot_gww
  lengths <- lengths[is.finite(lengths) & lengths > 0]
  mass <- mass[is.finite(mass) & mass > 0]
  if (!length(lengths) || !length(mass)) stop("No positive individual biometrics")
  tibble::tibble(n_pools = nrow(pools), n_individuals = nrow(individuals),
                 n_length = length(lengths), n_mass = length(mass),
                 median_length = stats::median(lengths),
                 length_q16 = unname(stats::quantile(lengths, .16)),
                 length_q84 = unname(stats::quantile(lengths, .84)),
                 median_ww = stats::median(mass),
                 ww_q16 = unname(stats::quantile(mass, .16)),
                 ww_q84 = unname(stats::quantile(mass, .84)))
}

if (isNamespace(environment())) utils::globalVariables(c(".env", "class", "season", "sample_type", "species", "date",
  "dry_content_percent", "mass_dry_percent", "lip_dw_percent", "concentration_basis",
  "sample_preparation", "mass_mean_ind_gww", "mass_sum_fish_gww", "mass_pool_eviscerated_gww",
  "taxa", "feeding_mode", "family", "compound", "compound_name", "matrix", "sample_TAG",
  "compartment", "sample_id", "unit", "concentration", "loq", "censored", "estimated",
  "eligible_prey", "N_tract", "scientific_name", "Phylum", "n_fish"))
