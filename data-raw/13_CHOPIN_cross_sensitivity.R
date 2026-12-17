# Descriptive comparison across individually tested scenarios; not a factorial
# combination of all assumptions and not a statistical uncertainty interval.
suppressPackageStartupMessages(library(tidyverse))
OUT <- "results/reviewer_checks"
dir.create(OUT, recursive = TRUE, showWarnings = FALSE)
keys <- c("family", "compound_name", "unit")
main <- readRDS("results/bmf_compare.rds")
ref <- main |> filter(scenario == "mle", diet_method == "biomass")
select_values <- function(d, val, analysis, id) {
  d |> transmute(across(all_of(keys)), analysis = .env$analysis,
                scenario_id = .env$id, bmf = .data[[val]])
}
logn <- read_csv("results/gamma_vs_lognormal/bmf_comparison.csv", show_col_types = FALSE)
mass <- read_csv("results/mass_quantiles/BMF_mass_quantile_scenarios.csv", show_col_types = FALSE)
loo <- read_csv(file.path(OUT, "LOO_species_detailed.csv"), show_col_types = FALSE)
season <- read_csv(file.path(OUT, "BMF_seasonal_prey_exploratory.csv"), show_col_types = FALSE)
siphon <- readRDS("results/bmf_siphon.rds")
values <- bind_rows(
  select_values(main, "bmf", "main_censor_diet", paste(main$scenario, main$diet_method, sep = "/")),
  select_values(logn, "bmf_lognormal", "lognormal", logn$diet_method),
  select_values(mass, "bmf", "mass", mass$mass_assumption),
  select_values(loo, "bmf_without_species", "leave_one_chemical_species_out", loo$removed_species),
  select_values(season, "bmf_season", "prey_season", season$season),
  select_values(siphon, "bmf", "siphon", as.character(siphon$factor_siphon))
)
stopifnot(!anyDuplicated(values[c(keys, "analysis", "scenario_id")]),
          !nrow(anti_join(values, ref, by = keys)),
          !nrow(anti_join(ref, values, by = keys)))
robustness <- values |> group_by(across(all_of(keys))) |>
  summarise(n_values = n(), n_valid = sum(is.finite(bmf)),
            bmf_min = if (any(is.finite(bmf))) min(bmf[is.finite(bmf)]) else NA_real_,
            bmf_max = if (any(is.finite(bmf))) max(bmf[is.finite(bmf)]) else NA_real_,
            .groups = "drop") |>
  mutate(classification = case_when(
    n_valid != n_values ~ "Incomplete",
    bmf_min > 1 ~ "Always > 1",
    bmf_max < 1 ~ "Always < 1",
    bmf_min < 1 & bmf_max > 1 ~ "Method-dependent",
    TRUE ~ "Includes BMF = 1"
  ))
write_csv(values, file.path(OUT, "BMF_cross_sensitivity_values.csv"))
write_csv(robustness, file.path(OUT, "BMF_cross_sensitivity_summary.csv"))
write_csv(count(robustness, family, classification),
          file.path(OUT, "BMF_cross_sensitivity_family.csv"))
