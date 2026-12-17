
<!-- README.md is generated from README.Rmd. Edit README.Rmd, not README.md. -->

# chopin.BMF

## Migration candidate 0.2.0.9001

**Final-review source candidate: analytical outputs must be rebuilt in R
before use.** The previous 0.2.0.9000 rebuild (39 passing tests; 0
errors, 1 documentation warning, 0 notes) is preserved under
archive/validated_0.2.0.9000. The final-review regression compares all
384 BMFs and both concentrations to that baseline. This revision has not
been executed in R. Historical data, figures and Word outputs are
preserved under archive/pre_migration, excluded from standard builds.
See FINAL_REVIEW.md and historical MIGRATION_NOTES.md. Do not install
the candidate as a derived-data package before running the full
launcher.

The validated data source is chopin.data 0.1.0 (the supplied source
ZIP). The recommended local procedure is:

``` r
# Run in a fresh R session in the chopin.BMF project root.
source_dir <- "C:/path/to/extracted/chopin.data"
install.packages(c("remotes", "tidyverse", "readxl", "janitor", "usethis",
  "digest", "ggrepel", "scales", "tidytext", "lubridate", "devtools",
  "flextable", "officer", "officedown", "knitr", "rmarkdown", "writexl",
  "testthat", "pak"))
remotes::install_local(source_dir, dependencies = TRUE, upgrade = "never", force = TRUE)
remotes::install_github("EMODnet/Btrait@1a55ffb7ec9aee8c7092ef62c0ef42d3d23203b4",
                        upgrade = "never")
Sys.setenv(CHOPIN_DATA_SOURCE_DIR = normalizePath(source_dir))
source("data-raw/00_RUN_ALL_FROM_SCRATCH.R")
```

The local route checks the exact supplied source files and relevant
installed data objects. The alternative remote route uses the pinned
commit in DESCRIPTION (if published). No old BMF data are silently
reused. A successful rebuild writes results/BUILD_COMPLETE; it is not
scientific approval. Review
results/reviewer_checks/BMF_validated_vs_revision.csv,
BMF_cross_sensitivity_summary.csv and BMF_old_vs_new.csv and the
fit/status/coverage audits; then document, test, check, reinstall and
render. The manuscript’s numerical prose remains provisional until
reviewed against the new results.

<!-- badges: start -->

[![R-CMD-check](https://github.com/FlorenceMounier/chopin.BMF/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/FlorenceMounier/chopin.BMF/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

## Overview

`chopin.BMF` is a reproducible R research package developed within the
CHOPIN study to assess **field-based predator-to-diet contaminant
concentration ratios** (operational biomagnification factors, BMFs) in
juvenile common sole (*Solea solea*) and benthic prey from the Seine
estuary, France.

The analysis focuses on three families of organic contaminants:

- Polychlorinated biphenyls (PCBs);
- Hexabromocyclododecane (HBCDD) isomers;
- Per- and polyfluoroalkyl substances (PFAS).

The package integrates contaminant concentrations in juvenile sole and
benthic macrofauna, stomach-content observations, and literature-derived
individual prey masses to reconstruct diet-weighted concentration
denominators, estimate BMFs, and assess their methodological
sensitivity.

### Scientific framework

The scientific framework combines chemical, biological, and ecological
information to characterise predator-to-diet contaminant concentration
ratios under field conditions.

The analytical approach involves four main components:

1.  **Contaminant concentration processing:** harmonisation of biotic
    contaminant concentrations, compound selection, and handling of
    left-censored observations.

2.  **Diet reconstruction:** estimation of dietary mass proportions by
    combining stomach-content observations with reference individual
    prey masses.

3.  **BMF estimation:** calculation of contaminant-specific ratios
    between juvenile sole concentrations and diet-weighted prey
    concentrations.

4.  **Methodological sensitivity analyses:** assessment of the influence
    of censoring assumptions, statistical distribution choice, prey-mass
    estimates, individual prey contributions, seasonal composition of
    prey-chemistry samples, and HBCDD isomer concentration bounds.

<figure>
<img src="man/figures/scientific_framework.png"
alt="Scientific framework of the CHOPIN study" />
<figcaption aria-hidden="true">Scientific framework of the CHOPIN
study</figcaption>
</figure>

*Figure 1. Scientific framework for estimating field-based
biomagnification factors in juvenile common sole and assessing their
methodological sensitivity.*

These BMFs are **field-based, concentration-normalised ratios**. They
should not be interpreted as direct measurements of contaminant uptake,
trophic transfer efficiency, or the physical contaminant concentration
of a reconstructed meal.

### Package architecture and reproducibility

The package is structured as an integrated analytical and scientific
reporting workflow, connecting source observations to documented
datasets, analytical results, methodological sensitivity assessments,
and manuscript outputs.

The reproducibility framework relies on:

- **Version-controlled inputs:** Git-pinned versions of `chopin.data`
  and `Btrait`, together with a checksum-verified reference prey-mass
  workbook from Gogina et al.

- **Scripted analytical pipeline:** sequential R scripts covering data
  preparation, diet reconstruction, BMF estimation, and methodological
  sensitivity analyses.

- **Documented outputs:** derived R datasets, analytical results, audit
  tables, and manuscript figures and tables.

- **Automated validation and provenance:** analytical preflight and
  post-run checks, SHA-256 source fingerprints, R and package version
  records, and GitHub Actions checks.

- **Scientific reporting and archiving:** reproducible R Markdown source
  documents for the main manuscript and Supplementary Information,
  together with versioned GitHub releases and Zenodo archives.

<figure>
<img src="man/figures/conceptual_workflow.png"
alt="Architecture of the chopin.BMF package" />
<figcaption aria-hidden="true">Architecture of the chopin.BMF
package</figcaption>
</figure>

*Figure 2. Architecture of the chopin.BMF package, from
version-controlled inputs to analytical outputs, scientific reporting,
and reproducible archiving.*

The complete source repository provides the code, derived datasets,
methodological sensitivity analyses, provenance records, and manuscript
source files required to reproduce the CHOPIN analyses.

The package can therefore be used both to explore the documented
analytical datasets and to rebuild the complete scientific workflow from
the original source observations.

N.B. Both conceptual diagrams are generated programmatically using R.
The source script (dev/01_CHOPIN_conceptual_diagrams.R) is provided to
support reproducibility, modification, and reuse of the illustrations.
The diagrams are conceptual representations of the analytical framework
and do not display measured data.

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
| `manuscript/Article.Rmd`, `manuscript/Article_SI.Rmd` | Main article and SI source documents. |
| `manuscript/tables/`, `manuscript/figures/` | Generated tables and figures used by the manuscripts. |
| `results/` | Intermediate results, scenario comparisons, sensitivity analyses, and audit outputs. |
| `inst/extdata/Gogina_data-2021-0002-01.xlsx` | Literature-derived prey-mass source workbook required for the analysis. |
| `manuscript/SI_crossrefs.R` | Generates supplementary table and figure references used in the main manuscript. |
| `man/figures/` | Scientific and architectural diagrams used in the README. |
| `dev/0-dev_history.Rmd` | Internal package maintenance, validation and release procedures. |
| `dev/01_CHOPIN_conceptual_diagrams.R` | Generates the scientific and package architecture diagrams in PNG, SVG, and PDF formats. |

The source scripts in `data-raw/` are needed to reproduce the study;
they are **not** included in a standard built-package installation
because `data-raw/` is listed in `.Rbuildignore`.

## Requirements and source data

- R **\>= 4.1** and `dplyr` **\>= 1.1.1**.
- The source-data package
  [`chopin.data`](https://github.com/FlorenceMounier/chopin.data),
  containing `contaminant_concentrations`, `soles_samples`,
  `benthos_samples`, `soles_stomach`, `soles_G0_pools_biometrics`,
  `contam_info`, and `species_classif`.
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

## Install dependencies

``` r
install.packages(c(
  "tidyverse", "readxl", "janitor", "usethis", "digest",
  "ggrepel", "scales", "tidytext", "lubridate", "devtools",
  "flextable", "officer", "officedown", "knitr", "rmarkdown",
  "writexl", "zip", "pak"
))

# Install Btrait and chopin.data from its appropriate source if not already installed.
# Keep a single source of truth: use the commit pinned in DESCRIPTION.
remotes <- trimws(strsplit(
  read.dcf("DESCRIPTION", fields = "Remotes")[1, 1], ",",
  fixed = TRUE)[[1]])
stopifnot(length(remotes) == 2L, all(nzchar(remotes)))
pak::pak(remotes)
```

The `Remotes` field in `DESCRIPTION` pins both `chopin.data` and
`Btrait` to specific Git commits. The installation command above reads
these references directly, avoiding duplication of commit identifiers in
this README. The analytical preflight checks the pinned commits or the
exact local chopin.data source files and installed objects before
rebuilding.

The pinned references should only be changed when an updated dependency
version has been intentionally selected and validated. Such a change
requires rebuilding and revalidating the analytical outputs.

A standard installation is useful only after regenerating the package
data. The following remote installation refers to a published, validated
version, not this source-only candidate:

``` r
pak::pak("FlorenceMounier/chopin.BMF")
```

However, to rerun the full analysis, **clone or download the complete
source repository**, rather than relying on this installation alone.

**macOS users:** The `Btrait` dependency requires XQuartz through its
graphical dependencies. If XQuartz is not already installed, download it
from <https://www.xquartz.org/> or install it using Homebrew
(`brew install --cask xquartz`) before installing the R dependencies.

## Full analytical rebuild

### 1. Obtain and open the source repository

To reproduce the published analyses, download the archived version of
`chopin.BMF` identified by the version-specific DOI provided in the
Citation and availability section. The complete source repository,
including its original directory structure, is required.

For development purposes, the GitHub repository can also be cloned using
the following commands:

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

This launcher executes the preflight checks, scripts **01, 02, 03, 03b
and 04–09** in order, followed by `10_CHOPIN_postrun_provenance.R` and
`11_CHOPIN_reproducibility_manifest.R`. Each script is sourced in its
own environment to minimise unintended dependencies on previously
created R objects.

The pipeline regenerates the analytical outputs, derived package
datasets, manuscript tables and figures, and reproducibility records.
The versioned source repository is archived separately in a permanent
repository to preserve the complete project structure and ensure
long-term accessibility.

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

After rebuilding the analytical outputs, install the updated local
package to ensure that manuscript compilation uses the regenerated
package datasets.

``` r
devtools::install(
  upgrade = FALSE,
  dependencies = FALSE,
  build_vignettes = FALSE
)
```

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

When using Microsoft Word, update all document fields (Ctrl+A followed
by F9) and save both documents to ensure that captions and
cross-references are correctly displayed.

The manuscript is **not** rendered by `00_RUN_ALL_FROM_SCRATCH.R`: run
the analytical scripts first, then render both documents. If a table or
figure cannot be found during knitting, inspect its path relative to
`manuscript/` and verify that the producing script was executed.

## Methodological scope and interpretation

The workflow reconstructs dietary chemical denominators using measured
concentrations of chemically characterised prey and dietary weights
estimated from stomach contents and literature-derived individual
masses. PCB and HBCDD concentrations are expressed on a lipid-weight
basis (ng/g lipid weight), whereas PFAS concentrations are expressed on
a dry-weight basis (ng/g dry weight). Sample-specific HBCDD limits of
quantification and PFAS limits of quantification are expressed on the
same mass basis as their corresponding concentrations. All PCB
concentrations are quantified and require no treatment of left-censored
observations. Diet weighting does not turn these normalised
concentrations into a physical reconstructed meal.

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

For publication-grade reproducibility, the recorded source fingerprints,
pinned and installed dependency commits, reference workbook checksum,
and R/package versions should be verified against the validated
analysis.

The Git provenance records the repository state at the time of manifest
generation. When generated outputs and provenance records are
subsequently committed, the final release commit may differ from the
commit recorded in the manifest. The SHA-256 source fingerprints
identify the individual source files, whereas the Git release tag and
version-specific archive DOI identify the final archived repository.

Uncommitted source modifications are reported through the `git_dirty`
field. A successful provenance check does not replace an independently
verified clean-environment rebuild.

``` r
h <- readr::read_csv(
  "results/provenance/source_hashes.csv",
  show_col_types = FALSE
)

stopifnot(
  nrow(h) > 0L,
  all(file.exists(h$file)),
  !anyDuplicated(h$file),
  !anyNA(h$sha256)
)

sha <- vapply(
  h$file,
  function(f) {
    digest::digest(f, algo = "sha256", file = TRUE)
  },
  character(1)
)

stopifnot(all(unname(sha) == h$sha256))

message(nrow(h), " source fingerprints verified.")
```

## Archival and release procedure

For each version associated with a manuscript submission or publication:

1.  Rebuild the analytical pipeline from a clean R session.
2.  Check the regenerated datasets, analytical results, supplementary
    tables, and figures.
3.  Validate the package documentation and install the updated local
    package.
4.  Render the Supplementary Information and main manuscript, in that
    order.
5.  Regenerate and verify the reproducibility manifest after all source
    files have been finalised.
6.  Commit the validated source files and outputs to Git.
7.  Create a versioned Git release tag corresponding to the validated
    analysis.
8.  Archive the complete tagged source repository in Zenodo, preserving
    its original directory structure.

The archived release provides the complete analytical workflow, derived
datasets, methodological sensitivity analyses, reproducibility records,
and manuscript source files. The manuscript and its Supplementary
Information are submitted separately to the journal.

The version-specific DOI identifies the exact archived release used to
produce the submitted results. Subsequent revisions should be archived
as new versions without replacing previously archived releases.

Detailed internal package maintenance and release commands are
documented in `dev/0-dev_history.Rmd`.

## Citation and availability

### Analysis code and derived data

The complete analytical workflow and derived datasets supporting this
study are available in the chopin.BMF R research package.

- Development repository:
  <https://github.com/FlorenceMounier/chopin.BMF>

- Archived release: \[VERSION\]

- Version-specific DOI: \[DOI\]

The archived release contains the complete source repository, including
analysis scripts, generated datasets, methodological sensitivity
analyses, reproducibility records, and manuscript source files.

### Source observations

The underlying observations from the CHOPIN project are provided in the
chopin.data R data package.

- Development repository:
  <https://github.com/FlorenceMounier/chopin.data>

- Source-data version: \[VERSION\]

- Version-specific DOI: \[DOI\]

The exact source-data commit required to reproduce the analyses is
pinned in the Remotes field of DESCRIPTION and recorded in the
reproducibility manifest.

### Associated publications

- Research article: \[ARTICLE REFERENCE AND DOI\]

- CHOPIN data descriptor: \[DATA PAPER REFERENCE AND DOI\]

When reproducing or citing the analyses, please refer to the
version-specific archived releases rather than the current GitHub
development branches.

## License

The analysis code is distributed under the MIT License; see `LICENSE`.

Source observations provided by `chopin.data` and third-party datasets
used in the analytical workflow remain subject to their respective
licensing and attribution requirements.

The third-party workbook Gogina_data-2021-0002-01.xlsx is reproduced
from Gogina, Zettler and Zettler (2021), Dataset of weight-to-weight
conversion factors for benthic macrofauna of the Baltic and the North
Seas (Data release 1), <https://doi.org/10.12754/data-2021-0002>,
licensed under CC BY 4.0
(<https://creativecommons.org/licenses/by/4.0/>). The original workbook
is retained without modification.
