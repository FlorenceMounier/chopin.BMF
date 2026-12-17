# ============================================================================
# CHOPIN | 05 - Sampling inventory for Supplementary Materials
# One record per sample_TAG x analysis type x contaminant family.
# Sources: {chopin.data} raw datasets; no inference from sample_TAG identifiers.
# Run AFTER scripts 01 and 02, from the root of the chopin.BMF project.
# ============================================================================

suppressPackageStartupMessages({
  library(chopin.data)
  library(tidyverse)
  library(lubridate)
})

OUT <- "manuscript/tables"
dir.create(OUT, showWarnings = FALSE, recursive = TRUE)
dir.create("results", showWarnings = FALSE, recursive = TRUE)

FOCUS_AGE <- "G0"              # NULL = include all age classes
CHEM_SCOPE <- "BMF"            # "BMF" = samples/families in scenarios.rds; "all" = raw assays
DIET_SCOPE <- "analysed"       # "analysed" = same prey filters as script 02; "all" = all G0 records
INCLUDE_BIOMETRICS <- FALSE    # TRUE = add separate biometric-analysis rows

source("R/source_contract.R", local = TRUE)
source("data-raw/00_CHOPIN_config.R", local = TRUE)
for (nm in c("contaminant_concentrations", "soles_samples", "benthos_samples", "soles_stomach",
             "soles_G0_pools_biometrics", "contam_info", "species_classif")) {
  data(list = nm, package = "chopin.data", envir = environment())
  if (!exists(nm, inherits = FALSE)) stop("Dataset missing: ", nm)
}

# ---- 1. Helpers: metadata are read, never guessed from sample IDs ----------

clean_chr <- function(x) {
  x <- trimws(as.character(x))
  x[x %in% c("", "NA", "NULL")] <- NA_character_
  x
}

get_field <- function(d, candidates) {
  hit <- intersect(candidates, names(d))
  if (length(hit)) clean_chr(d[[hit[1]]]) else rep(NA_character_, nrow(d))
}

parse_sample_date <- function(x) {
  if (inherits(x, "Date")) return(x)
  if (inherits(x, "POSIXt")) return(as.Date(x))
  if (is.numeric(x)) return(as.Date(x, origin = "1899-12-30"))
  x <- clean_chr(x)
  out <- suppressWarnings(as.Date(x, format = "%Y-%m-%d"))
  bad <- is.na(out) & !is.na(x)
  if (any(bad)) {
    out[bad] <- as.Date(lubridate::parse_date_time(
      x[bad], orders = c("ymd", "dmy", "mdy", "ymd HMS", "dmy HMS"),
      quiet = TRUE
    ))
  }
  out
}

collapse_values <- function(x) {
  x <- sort(unique(clean_chr(x)))
  x <- x[!is.na(x)]
  if (length(x)) paste(x, collapse = "; ") else NA_character_
}

filter_age <- function(d) {
  age_col <- intersect(c("class", "age_class", "age_classification"), names(d))
  if (is.null(FOCUS_AGE) || !length(age_col)) return(d)
  d[clean_chr(d[[age_col[1]]]) == FOCUS_AGE &
      !is.na(d[[age_col[1]]]), , drop = FALSE]
}

sample_metadata <- function(d, source) {
  date_col <- intersect(c("date", "sampling_date", "sample_date", "Date"), names(d))
  dates <- if (length(date_col)) parse_sample_date(d[[date_col[1]]]) else
    as.Date(rep(NA_character_, nrow(d)))
  raw_season <- get_field(d, c("season", "saison"))
  raw_campaign <- get_field(d, c("campaign", "campagne", "sampling_campaign",
                                  "campaign_id", "sampling_event"))
  # When no season is recorded, reproduce the operational seasonal split of
  # script 02 (August-December = autumn; otherwise spring).
  derived_season <- case_when(
    is.na(dates) ~ NA_character_,
    lubridate::month(dates) %in% 8:12 ~ "autumn",
    TRUE ~ "spring"
  )
  # YYYY-MM is a DATE-DERIVED grouping, NOT a recorded campaign identifier.
  derived_campaign <- if_else(is.na(dates), NA_character_, format(dates, "%Y-%m"))

  tibble(
    .row_id = seq_len(nrow(d)),
    matrix = get_field(d, "matrix"),
    sample_type = get_field(d, "sample_type"),
    sample_TAG = get_field(d, c("sample_TAG", "sample_tag", "sample_id")),
    date = as.character(dates),
    season = coalesce(raw_season, derived_season),
    season_source = case_when(
      !is.na(raw_season) ~ "Recorded in source",
      !is.na(derived_season) ~ "Derived using script 02 month rule",
      TRUE ~ "Missing"
    ),
    age_class = get_field(d, c("class", "age_class", "age_classification")),
    campaign = coalesce(raw_campaign, derived_campaign),
    campaign_source = case_when(
      !is.na(raw_campaign) ~ "Recorded in source",
      !is.na(derived_campaign) ~ "Derived from date (YYYY-MM)",
      TRUE ~ "Missing"
    ),
    source_dataset = source
  )
}

summarise_inventory <- function(x) {
  x |>
    filter(!is.na(sample_TAG)) |>
    group_by(matrix, sample_TAG, sample_type, analysis_type, contaminant_family,
             source_dataset) |>
    summarise(
      date = collapse_values(date),
      season = collapse_values(season),
      season_source = collapse_values(season_source),
      age_class = collapse_values(age_class),
      campaign = collapse_values(campaign),
      campaign_source = collapse_values(campaign_source),
      n_compounds = if (all(is.na(n_compounds))) NA_integer_
                    else max(n_compounds, na.rm = TRUE),
      .groups = "drop"
    )
}

# ---- 2. Determine chemical families from actually populated measurements ---
# Both quantified concentrations and the recorded value 0 (censored marker)
# count as analytical results. Merely having a chemical column is insufficient.

# In BMF mode count only analytes retained by script 01.
chemical_records <- if (CHEM_SCOPE == "BMF") {
  x <- readRDS("results/scenarios.rds")
  x |> transmute(across(all_of(sample_keys)), compound = compound_name, family)
} else if (CHEM_SCOPE == "all") {
  contaminant_concentrations |> filter(!is.na(censored)) |>
    select(all_of(chemical_keys), family)
} else stop("Invalid CHEM_SCOPE")
assert_key(chemical_records, chemical_keys, "inventory chemical record")

chemical_inventory <- function(d, source, analysis_type) {
  d <- if (source == "soles_samples") filter_age(d) else d
  assert_key(d, sample_keys, source)
  md <- sample_metadata(d, source)
  chemical_records |>
    semi_join(d, by = sample_keys) |>
    group_by(across(all_of(sample_keys)), family) |>
    summarise(n_compounds = n_distinct(compound), .groups = "drop") |>
    left_join(md, by = sample_keys, relationship = "many-to-one") |>
    transmute(matrix, sample_TAG, sample_type, date, season, season_source,
              age_class, campaign, campaign_source, source_dataset, analysis_type,
              contaminant_family = family, n_compounds) |>
    summarise_inventory()
}

sole_chemical <- chemical_inventory(soles_samples, "soles_samples", "Sole chemistry")
prey_chemical <- chemical_inventory(benthos_samples, "benthos_samples", "Benthic chemistry")

# ---- 3. Add stomach-contents and (optionally) biometric analyses -----------
# In soles_stomach, 'species' denotes the PREY taxon, not the sole's identity.

stomach_data <- filter_age(soles_stomach)
if (DIET_SCOPE == "analysed") {
  # Read exactly the selected observations used by script 02.
  stomach_data <- readRDS("results/diet_observations_retained.rds")
} else if (DIET_SCOPE != "all") {
  stop("DIET_SCOPE must be 'analysed' or 'all'")
}

stomach_inventory <- sample_metadata(stomach_data, "soles_stomach") |>
  mutate(analysis_type = "Stomach contents",
         contaminant_family = NA_character_, n_compounds = NA_integer_) |>
  summarise_inventory()

# Biometrics are also used to recover sole sampling dates if the chemical
# table has no date column. Multiple dates in one pool stay visible.
biometrics_metadata <- sample_metadata(
  soles_G0_pools_biometrics, "soles_G0_pools_biometrics"
) |>
  filter(!is.na(sample_TAG)) |>
  group_by(sample_TAG) |>
  summarise(date_bio = collapse_values(date),
            season_bio = collapse_values(season), .groups = "drop")

# Explicitly flag discrepancies rather than silently resolving them.
qa_sole_pool_seasons <- sole_chemical |>
  left_join(biometrics_metadata, by = "sample_TAG", relationship = "many-to-one") |>
  filter(!is.na(season), !is.na(season_bio), season != season_bio) |>
  select(sample_TAG, season_chemical = season, season_biometrics = season_bio,
         date_chemical = date, date_biometrics = date_bio)
readr::write_csv(qa_sole_pool_seasons,
                 file.path(OUT, "QA_sole_season_disagreements.csv"))

sole_chemical <- sole_chemical |>
  left_join(biometrics_metadata, by = "sample_TAG", relationship = "many-to-one") |>
  mutate(
    date = coalesce(date, date_bio),
    season_source = if_else(is.na(season) & !is.na(season_bio),
                            "Recovered from sole pool biometrics", season_source),
    season = coalesce(season, season_bio),
    campaign_from_bio = if_else(!is.na(date) & !str_detect(date, fixed(";")),
                                str_sub(date, 1, 7), NA_character_),
    campaign_source = if_else(is.na(campaign) & !is.na(campaign_from_bio),
                              "Derived from biometric sampling date", campaign_source),
    campaign = coalesce(campaign, campaign_from_bio)
  ) |>
  select(-date_bio, -season_bio, -campaign_from_bio)

# If documenting the BMF calculation, keep only chemistry sample/family
# combinations actually used by script 01 (rather than all raw assays).
chemical_rows <- bind_rows(sole_chemical, prey_chemical)
if (!nrow(chemical_rows)) stop("No chemical samples matched the requested scope")
if (!nrow(stomach_inventory)) warning("No stomach samples matched DIET_SCOPE")

inventory <- bind_rows(chemical_rows, stomach_inventory)
if (INCLUDE_BIOMETRICS) {
  biometric_inventory <- sample_metadata(
    soles_G0_pools_biometrics, "soles_G0_pools_biometrics"
  ) |>
    mutate(analysis_type = "Sole biometrics",
           contaminant_family = NA_character_, n_compounds = NA_integer_) |>
    summarise_inventory()
  inventory <- bind_rows(inventory, biometric_inventory)
}

# ---- 4. Export detailed and compact Supplementary tables ------------------

inventory <- inventory |>
  arrange(analysis_type, campaign, date, sample_TAG, contaminant_family)

inventory_compact <- inventory |>
  group_by(matrix, sample_TAG, sample_type, analysis_type, source_dataset) |>
  summarise(
    date = collapse_values(date),
    season = collapse_values(season),
    age_class = collapse_values(age_class),
    campaign = collapse_values(campaign),
    contaminant_family = collapse_values(contaminant_family),
    n_families = n_distinct(contaminant_family, na.rm = TRUE),
    .groups = "drop"
  ) |>
  arrange(analysis_type, campaign, date, sample_TAG)

# Requested seven columns: one row per sample ID x type of analysis.
table_supp <- inventory_compact |>
  transmute(
    `Sample ID` = sample_TAG,
    Matrix = matrix,
    `Sample type` = sample_type,
    `Sampling date(s)` = date,
    `Season` = season,
    `Age class` = age_class,
    `Campaign` = campaign,
    `Analysis type` = analysis_type,
    `Contaminant families` = replace_na(contaminant_family, "Not applicable")
  )

readr::write_csv(table_supp, file.path(OUT, "Table_Sx_sampling_inventory.csv"), na = "")
readr::write_csv(inventory, file.path(OUT, "Dataset_Sx_sampling_inventory_detailed.csv"), na = "")
saveRDS(inventory, "results/sample_inventory.rds")

# QA: do not conceal missing or conflicting source metadata.
qa_metadata <- inventory |>
  filter(is.na(date) | is.na(campaign) | str_detect(date, fixed(";")) |
           str_detect(season, fixed(";")) | str_detect(campaign, fixed(";")))
readr::write_csv(qa_metadata, file.path(OUT, "QA_sampling_metadata_to_check.csv"))

qa_counts <- inventory |>
  distinct(matrix, sample_TAG, sample_type, source_dataset, analysis_type, contaminant_family) |>
  count(source_dataset, analysis_type, contaminant_family, name = "n_sample_TAG")
readr::write_csv(qa_counts, file.path(OUT, "QA_sampling_counts.csv"))

# Optional Word table. Exact source detail remains in the CSV files.
if (requireNamespace("flextable", quietly = TRUE) &&
    requireNamespace("officer", quietly = TRUE)) {
  ft <- flextable::flextable(table_supp) |>
    flextable::theme_booktabs() |>
    flextable::fontsize(size = 8, part = "all") |>
    flextable::set_table_properties(layout = "autofit")
  flextable::save_as_docx(
    "Sampling inventory" = ft,
    path = file.path(OUT, "Table_Sx_sampling_inventory.docx")
  )
}

print(qa_counts, n = Inf)
message("Rows in compact table: ", nrow(table_supp))
message("Rows needing metadata verification: ", nrow(qa_metadata))
message("Sole chemistry/biometric season disagreements: ", nrow(qa_sole_pool_seasons))
message("Outputs written to: ", OUT)
