
<!-- README.md is generated from README.Rmd. Edit README.Rmd, not README.md. -->

# chopin.BMF

<!-- badges: start -->

[![R-CMD-check](https://github.com/FlorenceMounier/chopin.BMF/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/FlorenceMounier/chopin.BMF/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

## Overview

`chopin.BMF` is a reproducible R research package for assessing
**field-based predator-to-diet contaminant concentration ratios**
(operational biomagnification factors, BMFs) in juvenile common sole
(*Solea solea*) and benthic prey from the Seine estuary, France.

The analysis covers polychlorinated biphenyls (PCBs),
hexabromocyclododecane (HBCDD) isomers, and per- and polyfluoroalkyl
substances (PFAS). It combines juvenile sole chemistry, benthic prey
chemistry, stomach-content information, and literature-derived
individual prey masses to reconstruct diet-based concentration
denominators and investigate methodological sensitivity.

These BMFs are **field-based, concentration-normalised ratios**. They
should not be interpreted as direct measurements of contaminant uptake,
trophic transfer efficiency, or the physical contaminant concentration
of a reconstructed meal.

The repository contains the analyses, supplementary sensitivity
assessments, and source files for the main manuscript and its
Supplementary Information (SI).

## Repository contents

| Path | Purpose |
|:---|:---|
| `R/`, `data/`, `man/` | Package code, generated package datasets, and documentation (where present). |
| `data-raw/00_CHOPIN_config.R` | Central analysis settings, including sole sampling season. |
| `data-raw/00_RUN_ALL_FROM_SCRATCH.R` | Main entry point for rebuilding the analytical outputs. |
| `data-raw/00_CHOPIN_preflight.R` | Checks the availability of source data, required software, and input workbook. |
| `data-raw/01_CHOPIN_contamination_gamma.R` | Prepares biotic contaminant data, compound decisions, and censoring scenarios. |
| `data-raw/02_CHOPIN_diet.R` | Reconstructs diet proportions using stomach contents and reference prey masses. |
| `data-raw/03_CHOPIN_BMF_gamma.R` | Computes field-based BMF estimates and methodological comparisons. |
| `data-raw/03b_CHOPIN_zero_safe_sensitivity.R` | Complements log-ratio sensitivity analyses with bounded, zero-compatible contrasts. |
| `data-raw/04_CHOPIN_gamma_vs_lognormal.R` | Compares gamma and lognormal approaches for censored concentrations. |
| `data-raw/05_CHOPIN_sample_inventory_supplementary.R` | Produces sampling-inventory material for the SI. |
| `data-raw/06_CHOPIN_BMF_mass_quantiles.R` | Propagates Q25, median, and Q75 prey-mass assumptions to deterministic BMF sensitivity ranges. |
| `data-raw/07_CHOPIN_leave_one_prey_out.R` | Tests the influence of individual chemically analysed prey species. |
| `data-raw/08_CHOPIN_prey_season_sensitivity.R` | Examines the sensitivity to the seasonal composition of prey-chemistry samples. |
| `data-raw/09_CHOPIN_HBCDD_isomer_bounds.R` | Computes censoring-bound analyses for HBCDD isomers. |
| `data-raw/10_CHOPIN_postrun_provenance.R` | Checks the provenance and consistency of regenerated outputs. |
| `data-raw/11_CHOPIN_reproductibility_manifest.R` | Records R/package versions, SHA-256 fingerprints of source files, and local Git provenance. |
| `data-raw/12_CHOPIN_checked_submission_snapshot.R` | Creates an optional dated submission snapshot outside the project folder after verification. |
| `manuscript/Article.Rmd`, `manuscript/Article_SI.Rmd` | Main article and SI source documents. |
| `manuscript/tables/`, `manuscript/figures/` | Generated tables and figures used by the manuscripts. |
| `results/` | Intermediate results, scenario comparisons, sensitivity analyses, and audit outputs. |
| `inst/extdata/Gogina_data-2021-0002-01.xlsx` | Literature-derived prey-mass source workbook required for the analysis. |

The source scripts in `data-raw/` are needed to reproduce the study;
they are **not** included in a standard built-package installation
because `data-raw/` is listed in `.Rbuildignore`.

## Requirements and source data

- R **\>= 4.1** and `dplyr` **\>= 1.1.0**.
- The source-data package
  [`chopin.data`](https://github.com/FlorenceMounier/chopin.data),
  containing `soles_contam`, `benthos_contam`, `soles_stomach`,
  `soles_G0_pools_biometrics`, `contam_info`, and `species_classif`.
- The reference workbook `inst/extdata/Gogina_data-2021-0002-01.xlsx`
  supplied with the source repository.
- The analytic pipeline requires packages declared in `DESCRIPTION`,
  including `tidyverse`, `Btrait`, `readxl`, `janitor`, `usethis`,
  `ggrepel`, `scales`, `tidytext`, `lubridate`, and `digest` (for
  SHA-256 verification). Word outputs use `flextable`, `officer`,
  `officedown`, `knitr`, and `rmarkdown`.
- The full rebuild uses the **source checkout** of `chopin.BMF`; it does
  not require `chopin.BMF` to be separately installed in the R library.

`chopin.data` supplies **source observations**. Rebuilding from scratch
means starting without **derived outputs** in `data/`, `results/`, and
the generated manuscript figure/table folders; it does **not** mean
rebuilding without the required source data.

The literature-derived individual prey-mass reference workbook
(`inst/extdata/Gogina_data-2021-0002-01.xlsx`) is version-controlled
through its SHA-256 checksum, recorded in
`data-raw/source_checksums.csv`. The preflight script verifies the
workbook’s integrity before running the analysis pipeline. This ensures
that reconstructed dietary biomass contributions are calculated using
the documented source file.

### Install dependencies

``` r
install.packages(c(
  "tidyverse", "readxl", "janitor", "usethis", "digest",
  "ggrepel", "scales", "tidytext", "lubridate",
  "flextable", "officer", "officedown", "knitr", "rmarkdown",
  "writexl", "zip", "pak"
))

# Install Btrait from its appropriate source if not already installed.
# Keep a single source of truth: use the commit pinned in DESCRIPTION.
source_remote <- read.dcf("DESCRIPTION", fields = "Remotes")[1, 1]
stopifnot(!is.na(source_remote), nzchar(source_remote))
pak::pak(source_remote)
```

The `Remotes` entry in `DESCRIPTION` pins `chopin.data` to a specific
Git commit. Always update that entry to the **validated** source-data
commit before rebuilding a release. The installation command above reads
this field directly, avoiding a second, outdated SHA in this README.
Confirm that the installed `chopin.data` version corresponds to the
pinned commit.

A standard installation of the research package itself may be useful for
inspecting package objects:

``` r
pak::pak("FlorenceMounier/chopin.BMF")
```

However, to rerun the full analysis, **clone or download the complete
source repository**, rather than relying on this installation alone.

## Full analytical rebuild

### 1. Obtain and open the source repository

Clone it with Git (or download the repository ZIP from GitHub), then
open `chopin.BMF.Rproj` in RStudio:

``` bash
git clone https://github.com/FlorenceMounier/chopin.BMF.git
cd chopin.BMF
```

Run all commands below from the **project root**: the directory
containing `DESCRIPTION` and `data-raw/`.

### 2. Check the analysis settings

The central configuration file is `data-raw/00_CHOPIN_config.R`. In the
archived pipeline, the main setting is:

``` r
SOLE_SEASON <- "autumn"
SAVE_TO_PACKAGE <- TRUE
```

`SOLE_SEASON = "autumn"` selects the age-0 sole chemistry used for the
reference analyses; `SAVE_TO_PACKAGE = TRUE` allows the scripts to
regenerate relevant objects in `data/`.

### 3. Run the pipeline

``` r
source("data-raw/00_RUN_ALL_FROM_SCRATCH.R")
```

This launcher executes preflight, scripts **01, 02, 03, 03b and 04–09**
in order, and then runs `10_CHOPIN_postrun_provenance.R` and
`11_CHOPIN_reproductibility_manifest.R`. Each script is sourced in its
own environment. With the final call set to
`run_all(include_snapshot = FALSE)`, a routine rebuild **does not**
create a submission snapshot; the optional script 12 is run explicitly
only after final validation.

The main intermediate results include:

- `results/scenarios.rds`: censored-contaminant scenarios;
- `results/prey.rds`: chemically characterised prey data;
- `results/prop_diet.rds`: reconstructed dietary weights;
- `results/bmf_compare.rds`: reference and alternative field-based BMF
  estimates;
- `results/mass_quantiles/`: deterministic prey-mass sensitivity
  results;
- `results/reviewer_checks/`: provenance checks.

Scripts also create tables and figures under `manuscript/tables/` and
`manuscript/figures/`.

The zero-compatible sensitivity script
`03b_CHOPIN_zero_safe_sensitivity.R` is included in the launcher
immediately after script 03. Its results are regenerated automatically;
it does not need to be sourced separately.

### 4. Render the manuscript and Supplementary Information

The manuscript sources are `manuscript/Article.Rmd` and
`manuscript/Article_SI.Rmd`. They produce Word documents using the
project templates and bibliography.

Open each Rmd in RStudio and use **Knit**, or render programmatically
once paths to generated tables and figures are consistent with the
document’s working directory:

``` r
rmarkdown::render(
  "manuscript/Article_SI.Rmd",
  knit_root_dir = normalizePath("manuscript")
)

rmarkdown::render(
  "manuscript/Article.Rmd",
  knit_root_dir = normalizePath("manuscript")
)
```

The manuscript is **not** rendered by `00_RUN_ALL_FROM_SCRATCH.R`: run
the analytical scripts first, then render both documents. If a table or
figure cannot be found during knitting, inspect its path relative to
`manuscript/` and verify that the producing script was executed.

## Methodological scope and interpretation

The workflow reconstructs dietary chemical denominators using measured
concentrations of chemically characterised prey and dietary weights
estimated from stomach contents and literature-derived individual
masses. Chemical concentrations for PCB and HBCDD are lipid-normalised,
while PFAS follow their respective analytical normalisation. Diet
weighting does not turn these normalised concentrations into a physical
reconstructed meal.

Sensitivity assessments examine alternative treatment of censored
values, diet weighting, prey-mass Q25/median/Q75 assumptions, omission
of chemically characterised prey species, prey sampling season, and
HBCDD-specific censoring bounds.

- The **Q25/median/Q75 ranges are deterministic sensitivity ranges**,
  not confidence intervals or credible intervals; the minimum and
  maximum are calculated across the tested scenarios and need not
  correspond to Q25 and Q75 respectively.
- The **leave-one-prey-out** analysis tests the influence of species
  represented in the chemical dataset, **not** uncertainty about the
  identity of prey actually consumed.
- HBCDD censoring bounds are analytical bounds under specified
  assumptions, **not** statistical confidence intervals.
- Ratios above or below unity should not, by themselves, be interpreted
  as proof of trophic transfer efficiency, causal biomagnification, or
  in-vivo metabolism.

Refer to `manuscript/Article.Rmd` and `manuscript/Article_SI.Rmd` for
the detailed methods, selection rules, results, and limitations.

## Validation and provenance

The pipeline runs the post-run consistency check (script 10) and
automatically records source fingerprints, installed `chopin.data`
metadata, Git commit information, and `sessionInfo()` through the
reproducibility manifest (script 11). To check the package itself:

``` r
# Post-run checks and the manifest are already run by the main launcher.
# Optional independent package check (requires devtools):
devtools::check()

# Review the provenance records:
readr::read_csv("results/provenance/chopin_data_version.csv", show_col_types = FALSE)
readr::read_csv("results/provenance/git_provenance.csv", show_col_types = FALSE)
```

For publication-grade reproducibility, verify that the `chopin.BMF` Git
commit, the pinned and installed `chopin.data` commit, the workbook’s
SHA-256 fingerprint, and R/package versions match the final validated
analysis. A commit SHA does not fully identify uncommitted local
changes: inspect `git_dirty` in the manifest. A successful provenance
check is not a substitute for an independently verified
clean-environment rebuild.

Once the analyses and manuscripts have been reviewed, the optional
snapshot can be created:

``` r
# Run once after all analyses and both Word documents have been checked:
source("data-raw/12_CHOPIN_checked_submission_snapshot.R")
```

The routine launcher should end with
`run_all(include_snapshot = FALSE)`. Script 12 creates a dated archive
under `CHOPIN_submission_snapshots/` in the **parent directory** of the
project, and refuses to overwrite an existing archive of the same date.
It is deliberately not run during normal analyses.

## Citation and availability

The manuscript and associated data publication are in preparation. Add
the **final article citation, data-paper citation, permanent archive
DOI, and exact software release/tag** once they are available. Do not
cite the repository’s current `main` branch as a fixed archival version.

**Repository:** <https://github.com/FlorenceMounier/chopin.BMF>\
**Source-data repository:**
<https://github.com/FlorenceMounier/chopin.data>

## License

MIT License; see `LICENSE`.
