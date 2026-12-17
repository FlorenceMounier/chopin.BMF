# CHOPIN | 00 - PREFLIGHT: only SOURCE data are required.
# No results/*.rds, data/*.rda, figures or tables are needed at this stage.
# Run from the project root, before scripts 01-09.
source("data-raw/00_CHOPIN_config.R", local = TRUE)

if (!file.exists("DESCRIPTION") ||
    !any(readLines("DESCRIPTION") == "Package: chopin.BMF")) {
  stop("Open the chopin.BMF project root before running the scripts.")
}
required_files <- c(
  "data-raw/01_CHOPIN_contamination_gamma.R",
  "data-raw/02_CHOPIN_diet.R",
  "data-raw/03_CHOPIN_BMF_gamma.R",
  "data-raw/04_CHOPIN_gamma_vs_lognormal.R",
  "inst/extdata/Gogina_data-2021-0002-01.xlsx"
)
if (any(!file.exists(required_files))) {
  stop("Missing SOURCE files: ",
       paste(required_files[!file.exists(required_files)], collapse = ", "))
}



# Validate packages required to read and verify the checksum manifest.
for (pkg in c("readr", "dplyr", "digest")) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    stop("Missing preflight dependency: ", pkg, ". Install it before rebuilding.")
  }
}

# Verify the exact Gogina source workbook

checksum_file <- "data-raw/source_checksums.csv"

if (!file.exists(checksum_file)) {
  stop("Missing source checksum manifest: ", checksum_file)
}

checksums <- readr::read_csv(
  checksum_file,
  show_col_types = FALSE
)

gogina_path <- "inst/extdata/Gogina_data-2021-0002-01.xlsx"

expected_sha256 <- checksums |>
  dplyr::filter(file == gogina_path) |>
  dplyr::pull(sha256)

if (length(expected_sha256) != 1L) {
  stop("Expected exactly one checksum for the Gogina workbook.")
}

if (!file.exists(gogina_path)) {
  stop("Missing Gogina source workbook: ", gogina_path)
}

actual_sha256 <- digest::digest(
  object = gogina_path,
  algo = "sha256",
  file = TRUE
)

if (!identical(actual_sha256, expected_sha256)) {
  stop(
    "Gogina source workbook checksum mismatch!\n",
    "Expected: ", expected_sha256, "\n",
    "Observed: ", actual_sha256, "\n",
    "Check the source workbook version."
  )
}

message("Gogina workbook SHA-256 verified.")


required_packages <- c(
  # Data sources
  "chopin.data", "Btrait",

  # Data preparation and analyses
  "tidyverse", "dplyr", "purrr",
  "forcats", "tibble", "readr",
  "readxl", "writexl",
  "janitor", "lubridate",
  "tidytext", "stringr",

  # Figures
  "ggrepel", "scales",

  # Word / R Markdown outputs
  "rmarkdown", "knitr",
  "officedown", "officer",
  "flextable",

  # Package data creation
  "usethis", "digest"
)

missing_packages <- required_packages[
  !vapply(
    required_packages,
    requireNamespace,
    quietly = TRUE,
    FUN.VALUE = logical(1)
  )
]

if (length(missing_packages)) {
  stop(
    "Missing packages: ",
    paste(missing_packages, collapse = ", "),
    "\nInstall the missing dependencies before running the pipeline."
  )
}

if (getRversion() < "4.1.0" || utils::packageVersion("dplyr") < "1.1.0") {
  stop("This pipeline requires R >= 4.1 and dplyr >= 1.1.")
}
if (!identical(SOLE_SEASON, "autumn")) {
  stop("Set SOLE_SEASON in data-raw/00_CHOPIN_config.R.")
}

suppressPackageStartupMessages(library(dplyr))
source("R/source_keys.R", local = TRUE)
source("R/prepare_bmf_chemistry.R", local = TRUE)
source("R/prepare_diet_observations.R", local = TRUE)
source_objects <- c("contaminant_concentrations", "soles_samples", "benthos_samples",
                    "soles_stomach", "soles_G0_pools_biometrics", "species_classif",
                    "contam_info", "isotopes", "hbcdd_loq")
loaded <- new.env(parent = emptyenv())
for (nm in source_objects) {
  utils::data(list = nm, package = "chopin.data", envir = loaded)
  if (!exists(nm, envir = loaded, inherits = FALSE)) stop("Missing source dataset: ", nm)
}

remotes <- trimws(strsplit(read.dcf("DESCRIPTION", fields = "Remotes")[1,1],
                            ",", fixed = TRUE)[[1]])
remote <- remotes[startsWith(remotes, "FlorenceMounier/chopin.data@")]
stopifnot(length(remote) == 1L)
normalize_sha <- function(x) tolower(trimws(unname(as.character(x))))
expected_sha <- normalize_sha(sub("^.*@", "", remote))
installed_sha <- normalize_sha(utils::packageDescription("chopin.data")$RemoteSha)
stopifnot(length(expected_sha) == 1L, grepl("^[0-9a-f]{40}$", expected_sha))
if (as.character(utils::packageVersion("chopin.data")) != "0.1.0")
  stop("Expected validated chopin.data 0.1.0")
source_dir <- Sys.getenv("CHOPIN_DATA_SOURCE_DIR", unset = "")
if (nzchar(source_dir)) {
  manifest <- readr::read_csv("data-raw/chopin_data_source_checksums.csv", show_col_types = FALSE)
  paths <- file.path(source_dir, manifest$file)
  if (any(!file.exists(paths))) stop("Missing validated source files under CHOPIN_DATA_SOURCE_DIR")
  actual <- vapply(paths, function(f) digest::digest(f, algo = "sha256", file = TRUE), character(1))
  if (!identical(unname(actual), manifest$sha256)) stop("Validated chopin.data source checksum mismatch")
  for (nm in source_objects) {
    original <- new.env(parent = emptyenv())
    load(file.path(source_dir, "data", paste0(nm, ".rda")), envir = original)
    if (!exists(nm, original, inherits = FALSE) ||
        !identical(get(nm, original), get(nm, loaded)))
      stop("Installed source object differs from validated local source: ", nm)
  }
  verification_mode <- "validated_local_source_files_and_objects"
} else {
  if (length(installed_sha) != 1L || is.na(installed_sha) || installed_sha != expected_sha)
    stop("chopin.data SHA mismatch or unavailable. Install pinned remote or set CHOPIN_DATA_SOURCE_DIR to the supplied extracted source.")
  verification_mode <- "pinned_remote_sha"
}
prepared <- prepare_bmf_chemistry(loaded$contaminant_concentrations, loaded$soles_samples,
                                  loaded$benthos_samples, SOLE_SEASON)
stopifnot(nrow(prepared$metadata) == 60L, nrow(prepared$all) == 3120L,
          nrow(prepared$available) == 2790L,
          sum(prepared$available$censored) == 1132L,
          sum(prepared$available$estimated) == 6L)
diet <- prepare_diet_observations(loaded$soles_stomach, loaded$species_classif, MIN_FISH_PER_TAXON)
stopifnot(nrow(diet$retained) == 347L, n_distinct(diet$retained$sample_TAG) == 124L,
          n_distinct(diet$retained$species) == 26L, sum(diet$retained$N_tract) == 1509)
message("Canonical source data and focus checks passed: ", verification_mode)

# ---- Verify pinned Btrait commit ----

remote_btrait <- grep(
  "^EMODnet/Btrait@",
  remotes,
  value = TRUE
)

stopifnot(length(remote_btrait) == 1L)

expected_btrait_sha <- normalize_sha(
  sub("^.*@", "", remote_btrait)
)

installed_btrait_sha <- normalize_sha(
  utils::packageDescription("Btrait")$RemoteSha
)

if (length(installed_btrait_sha) != 1L ||
    is.na(installed_btrait_sha) ||
    !nzchar(installed_btrait_sha)) {
  stop("Cannot verify Btrait RemoteSha.")
}

if (installed_btrait_sha != expected_btrait_sha) {
  stop(
    "Btrait SHA mismatch: expected ",
    expected_btrait_sha,
    "; installed ",
    installed_btrait_sha
  )
}

message("Btrait SHA verified: ", installed_btrait_sha)


sole_seasons <- loaded$soles_samples |>
  filter(class == "G0", sample_type == "pool") |>
  count(season, name = "n_pools")
print(sole_seasons)
if (isTRUE(SAVE_TO_PACKAGE) && !requireNamespace("usethis", quietly = TRUE)) {
  stop("usethis required when SAVE_TO_PACKAGE = TRUE")
}
for (d in c("data", "results", "manuscript/figures", "manuscript/tables")) {
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
}
write.csv(sole_seasons, "results/source_sole_seasons.csv", row.names = FALSE)
writeLines(c(
  paste0("SOLE_SEASON=", SOLE_SEASON),
  paste0("chopin.data_version=", as.character(utils::packageVersion("chopin.data"))),
  paste0("R_version=", as.character(getRversion())),
  paste0("SAVE_TO_PACKAGE=", SAVE_TO_PACKAGE),
  paste0("source_verification=", verification_mode),
  paste0("expected_source_sha=", expected_sha)
), "results/source_configuration.txt")
message("00 preflight passed: raw data and tools available; no prior results required.")

source_fingerprints <- tibble::tibble(object = source_objects, sha256 = vapply(
  source_objects, function(nm) digest::digest(get(nm, loaded), algo = "sha256"), character(1)))
readr::write_csv(source_fingerprints, "results/source_object_fingerprints.csv")
