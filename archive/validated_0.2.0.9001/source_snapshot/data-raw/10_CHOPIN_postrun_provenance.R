# Validate actual generated records against the canonical source and configuration.
suppressPackageStartupMessages({library(chopin.data); library(tidyverse)})
source("data-raw/00_CHOPIN_config.R", local = TRUE)
source("R/source_contract.R", local = TRUE)
source("R/bmf_core.R", local = TRUE)
OUT <- "results/reviewer_checks"
dir.create(OUT, recursive = TRUE, showWarnings = FALSE)
for (nm in c("contaminant_concentrations", "soles_samples", "benthos_samples",
             "soles_stomach", "species_classif")) data(list = nm, package = "chopin.data", envir = environment())
expected <- prepare_bmf_chemistry(contaminant_concentrations, soles_samples, benthos_samples, SOLE_SEASON)
keys <- c(sample_keys, "compound_name")
dat <- readRDS("results/scenarios.rds")
all_saved <- readRDS("results/chemistry_all_records.rds")
stopifnot(identical(all_saved, expected$all))
assert_key(dat, keys, "scenarios")
audit <- expected$available |> group_by(compartment, family, compound_name) |>
  summarise(pct = 100 * mean(censored), .groups = "drop") |>
  group_by(family, compound_name) |>
  summarise(retained = n_distinct(compartment) == 2L &&
              (first(family) == "HBCDD" || all(pct < CENSOR_LIMIT)), .groups = "drop")
keep <- audit |> filter(retained) |> select(family, compound_name)
actual <- readRDS("results/selected_compound_keys.rds")
stopifnot(nrow(keep) == 32L, nrow(actual) == nrow(keep),
          !nrow(anti_join(keep, actual, by = c("family", "compound_name"))),
          !nrow(anti_join(actual, keep, by = c("family", "compound_name"))))
expected_rows <- expected$available |> semi_join(keep, by = c("family", "compound_name"))
stopifnot(nrow(expected_rows) == nrow(dat),
          !nrow(anti_join(expected_rows, dat, by = keys)),
          !nrow(anti_join(dat, expected_rows, by = keys)))
cols <- c(keys, "concentration", "censored", "estimated", "loq", "unit", "reported_value",
          "loq_source", "source_sheet", "source_row", "observation_status")
stopifnot(identical(dat |> select(all_of(cols)) |> arrange(across(all_of(keys))),
                    expected_rows |> select(all_of(cols)) |> arrange(across(all_of(keys)))))
for (v in c("value_zero", "value_loq_half", "value_loq", "value_mle")) {
  x <- dat[[v]]
  stopifnot(all(is.finite(x)), all(x >= 0),
            all(x[!dat$censored] == dat$concentration[!dat$censored]),
            all(x[dat$censored] <= dat$loq[dat$censored] * (1 + 1e-8)))
}
stopifnot(all(dat$value_zero[dat$censored] == 0),
          all(dat$value_loq_half[dat$censored] == dat$loq[dat$censored]/2),
          all(dat$value_loq[dat$censored] == dat$loq[dat$censored]))
diet <- prepare_diet_observations(soles_stomach, species_classif, MIN_FISH_PER_TAXON)
stopifnot(identical(diet$retained, readRDS("results/diet_observations_retained.rds")))
weights <- readRDS("results/prop_diet.rds")
stopifnot(!anyDuplicated(weights$Phylum), all(is.finite(weights$p_numeric_phylum)),
          all(is.finite(weights$p_biomass_phylum)), all(weights$p_numeric_phylum >= 0),
          all(weights$p_biomass_phylum >= 0),
          abs(sum(weights$p_numeric_phylum) - 1) < 1e-8,
          abs(sum(weights$p_biomass_phylum) - 1) < 1e-8)
bmf <- readRDS("results/bmf_compare.rds")
bmf_keys <- c("family", "compound_name", "unit", "scenario", "diet_method")
assert_key(bmf, bmf_keys, "BMF")
stopifnot(nrow(bmf) == 384L,
          all(is.na(bmf$bmf) | (is.finite(bmf$bmf) & bmf$bmf >= 0)),
          isTRUE(all.equal(bmf$bmf, safe_ratio(bmf$c_sole, bmf$c_diet), tolerance = 1e-10)))
# Compare all new BMFs to old snapshot; historical changes are expected, not automatic failures.
old_path <- "archive/pre_migration/results/bmf_compare.csv"
if (file.exists(old_path)) {
  old <- readr::read_csv(old_path, show_col_types = FALSE) |>
    select(all_of(bmf_keys), old_bmf = bmf, old_c_sole = c_sole, old_c_diet = c_diet)
  comparison <- full_join(old, bmf |> select(all_of(bmf_keys), new_bmf = bmf,
    new_c_sole = c_sole, new_c_diet = c_diet), by = bmf_keys, relationship = "one-to-one") |>
    mutate(delta = new_bmf - old_bmf,
           threshold_change = if_else(is.finite(old_bmf) & is.finite(new_bmf),
                                      (old_bmf > 1) != (new_bmf > 1), NA))
  write_csv(comparison, file.path(OUT, "BMF_old_vs_new.csv"))
}
write_csv(expected$metadata |> filter(matrix == "sole"), file.path(OUT, "01_sole_pool_provenance.csv"))
write_csv(expected$metadata |> filter(matrix == "benthos") |> count(season, name = "n_prey_pools"),
          file.path(OUT, "02_prey_pool_seasons.csv"))
write_csv(tibble(item = c("chemistry_records", "available_records", "retained_compounds",
                          "diet_records", "diet_fish", "bmf_rows"),
                 value = c(nrow(all_saved), nrow(expected$available), nrow(keep),
                           nrow(diet$retained), n_distinct(diet$retained$sample_TAG), nrow(bmf))),
          file.path(OUT, "03_validation_summary.csv"))
writeLines(capture.output(sessionInfo()), file.path(OUT, "04_sessionInfo.txt"))
# New diagnostics must be complete and use the same reference groups.
fit <- readRDS("results/fit_comparison.rds")
fitted <- fit$fit_status == "fitted"
stopifnot(nrow(fit) == 960L,
          all(fit$n_observations == fit$n_censored + fit$n_positive_observations),
          all(fit$n_imputed == fit$n_imputed_mle + fit$n_imputed_loq_half),
          all(is.finite(fit$log_likelihood[fitted])),
          all(is.finite(fit$AIC[fitted])),
          all(is.na(fit$AIC[!fitted])),
          isTRUE(all.equal(fit$AIC[fitted], 4 - 2 * fit$log_likelihood[fitted])))
biom <- readr::read_csv("results/autumn_G0_biometrics.csv", show_col_types = FALSE)
stopifnot(nrow(biom) == 1L, biom$n_pools == 10L, biom$n_individuals == 98L,
          isTRUE(all.equal(biom$median_length, 10.5)),
          isTRUE(all.equal(biom$median_ww, 8.9159)))
robustness <- readr::read_csv(file.path(OUT, "BMF_cross_sensitivity_summary.csv"),
                              show_col_types = FALSE)
stopifnot(nrow(robustness) == 32L, sum(robustness$n_values) == 1344L,
          all(robustness$n_values == robustness$n_valid),
          sum(robustness$classification == "Always > 1") == 3L,
          sum(robustness$classification == "Always < 1") == 7L,
          sum(robustness$classification == "Method-dependent") == 22L)
# Changes in the final-review candidate are documentation/diagnostic changes,
# not a new estimand. Compare to the locally validated rebuild.
baseline_path <- "archive/validated_0.2.0.9000/results/bmf_compare.csv"
if (!identical(digest::digest(baseline_path, algo = "sha256", file = TRUE),
               "18f508a31c64efc62b166b84e667fe58db8d68aeb6cca898c667a322ae2c9cd0"))
  stop("Validated BMF baseline checksum mismatch")
validated <- readr::read_csv(baseline_path, show_col_types = FALSE)
assert_key(validated, bmf_keys, "validated baseline BMF")
stopifnot(nrow(validated) == nrow(bmf),
          !nrow(anti_join(validated, bmf, by = bmf_keys)),
          !nrow(anti_join(bmf, validated, by = bmf_keys)))
regression <- validated |>
  select(all_of(bmf_keys), validated_bmf = bmf, validated_c_sole = c_sole,
         validated_c_diet = c_diet) |>
  inner_join(bmf |> select(all_of(bmf_keys), bmf, c_sole, c_diet),
             by = bmf_keys, relationship = "one-to-one") |>
  mutate(delta = bmf - validated_bmf)
write_csv(regression, file.path(OUT, "BMF_validated_vs_revision.csv"))
for (field in c("bmf", "c_sole", "c_diet")) {
  if (!isTRUE(all.equal(regression[[field]], regression[[paste0("validated_", field)]],
                        tolerance = 1e-8))) stop("Final-review regression mismatch: ", field)
}
message("Post-run key, source value, censoring, diet and BMF checks passed.")
