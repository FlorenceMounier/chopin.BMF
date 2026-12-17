#' Validate the long-form chemical contract
#'
#' Check canonical dry-weight units and preserve distinct positive, censored, estimated and missing states.
#' @noRd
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

#' Prepare autumn G0 and benthic chemistry
#'
#' Join metadata on the complete sample key; retain only the reference biotic compound scope.
#' Convert PCB/HBCDD concentrations and LOQs to lipid weight, retain PFAS on dry weight.
#' Return all records, available observations and sample metadata separately.
#' @noRd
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
