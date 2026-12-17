# chopin.BMF

**Field-based biomagnification in juvenile common sole (*Solea solea*) —
Seine estuary, France**

`chopin.BMF` is an R research package developed within the CHOPIN study
to estimate field-based predator-to-diet contaminant concentration
ratios (operational biomagnification factors, BMFs) and assess their
sensitivity to analytical and dietary assumptions.

[Scientific framework](#scientific-framework) · [Explore the
data](#explore-the-data) · [Reproduce the
study](#full-analytical-rebuild) ·
[Validation](#validation-and-provenance) ·
[Citation](#citation-and-availability)

> **Publication version — 0.2.0.** This version consolidates the
> validated analytical workflow associated with the CHOPIN
> biomagnification study, including scientific validation,
> reproducibility checks, publication figures and supplementary
> analyses.

## Overview

The package combines three complementary sources of information:

- **Predator chemistry:** autumn age-0 juvenile sole (G0).
- **Prey chemistry:** benthic macrofauna sampled in spring and autumn.
- **Diet observations:** autumn stomach contents and literature-derived
  individual prey masses.

Three organic contaminant families are investigated: polychlorinated
biphenyls (PCBs), hexabromocyclododecane (HBCDD) isomers, and per- and
polyfluoroalkyl substances (PFAS).

The source observations are distributed separately through
[`chopin.data`](https://github.com/FlorenceMounier/chopin.data). The BMF
package provides the **derived analytical datasets**, calculation
workflow, sensitivity analyses and manuscript sources.

### Reference analysis at a glance

| Biological material | Chemical analysis | Methodological scenarios |
|:---|:---|:---|
| 10 autumn G0 sole chemistry pools | 52 compounds in the inventory | 4 censoring treatments |
| 98 individual biometric observations | 32 compounds retained | 3 dietary weighting methods |
| 50 benthic chemistry pools | 19 PCB, 3 HBCDD, 10 PFAS | 384 compound-by-method BMF estimates |
| 124 retained digestive-tract identifiers | 20 compounds excluded (PFAS) | 1,344 separately tested sensitivity values |

These are reference counts for the validated analytical design, not
numbers of independent replicates or confidence-interval simulations.
G1/G2 soles and isotope measurements are not part of the BMF analysis.

### Scientific framework

![Conceptual framework: predator chemistry, prey chemistry, dietary
reconstruction and BMF
estimation](reference/figures/scientific_framework.png)

Conceptual framework: predator chemistry, prey chemistry, dietary
reconstruction and BMF estimation

*Conceptual framework for estimating operational BMFs and assessing
their methodological sensitivity. The diagram does not display observed
data.*

The reference analysis proceeds in four steps:

1.  **Prepare chemical data** — harmonise concentration units and LOQs,
    apply compound-selection rules and treat left-censored measurements.
2.  **Reconstruct the diet** — derive numerical and estimated biomass
    proportions from digestive observations and individual prey-mass
    references.
3.  **Estimate BMFs** — compare mean sole concentrations with chemically
    reconstructed diet concentrations.
4.  **Assess sensitivity** — vary censoring, weighting, prey-mass
    assumptions, chemically characterised prey species and temporal
    coverage.

## Methodological scope and interpretation

The operational BMF for a given compound is the ratio of the mean
normalised sole concentration to a weighted mean of prey-phylum
concentrations. Prey concentrations are first averaged by species, then
across species within each phylum. Diet weights are renormalised over
phyla with available chemical concentrations.

| Contaminant family | Concentration basis     |
|:-------------------|:------------------------|
| PCB                | ng/g total lipid weight |
| HBCDD              | ng/g total lipid weight |
| PFAS               | ng/g dry weight         |

LOQs are converted to the same basis as the corresponding
concentrations. The reference G0 chemical concentrations are reported
relative to whole-fish mass before dissection; the analysed homogenate
excludes the digestive tract. The normalisation uses measured dry-matter
and lipid information from the homogenate, as appropriate.

The main workflow compares equal, numerical and biomass-based dietary
weighting and four treatments of censored values (zero, LOQ/2, LOQ and
gamma-MLE with a documented LOQ/2 fallback). Model choice is assessed
through paired gamma/lognormal comparisons. PCB concentrations in the
reference dataset are quantified, so do not require censoring treatment.

**Interpretation matters:** these dimensionless ratios are field-based,
concentration-normalised estimates. They are not direct measurements of
contaminant uptake, trophic transfer efficiency, ingested dose or the
physical contaminant concentration of a meal.

Additional sensitivity analyses address:

- alternative bivalve siphon correction factors and individual prey
  masses (Q25, median and Q75);
- omission of individual chemically characterised prey species;
- spring-only versus autumn-only prey chemistry;
- zero-compatible sensitivity metrics and HBCDD-specific analytical
  bounds;
- compound-specific robustness relative to a ratio of one across the
  separately tested scenarios.

Mass-quantile ranges, cross-scenario extrema and HBCDD analytical bounds
are **not statistical confidence intervals**. Species omission tests
chemical representation, not the identity of prey actually ingested.
Seasonal scenarios do not establish causal seasonal effects; predator
and prey pools are not individually paired. See the
[article](https://FlorenceMounier.github.io/chopin.BMF/manuscript/Article.Rmd)
and [supplementary
information](https://FlorenceMounier.github.io/chopin.BMF/manuscript/Article_SI.Rmd)
for the selection rules, assumptions and limitations.

## Explore the data

If you only need the documented analytical datasets, install a validated
version containing the generated `.rda` objects. For a source-only
development checkout, complete the [analytical
rebuild](#full-analytical-rebuild) first.

``` r

library(chopin.BMF)

# Inspect the available package datasets.
data(package = "chopin.BMF")

# Compare BMFs and dietary weighting methods.
head(chopin.BMF::bmf_compare)

# Extract the reference gamma-MLE, biomass-weighted estimates.
reference_bmf <- chopin.BMF::bmf_compare |>
  dplyr::filter(scenario == "mle", diet_method == "biomass")

head(reference_bmf[, c("family", "compound_name", "unit",
                       "c_sole", "c_diet", "bmf")])

# Inspect reconstructed phylum-level diet weights.
chopin.BMF::prop_diet
```

Selected documented datasets:

| Dataset | Contents |
|:---|:---|
| `sole`, `prey` | Prepared chemical observations and associated provenance |
| `scenarios` | Concentrations under the four censoring treatments |
| `compound_decisions` | Compound-selection decisions |
| `fit_audit` | Gamma-fit and imputation diagnostics |
| `mass_stats_matches` | Reference prey-mass estimates and taxonomic matching |
| `prop_diet` | Numerical and estimated biomass proportions by phylum |
| `bmf_compare` | Compound-specific BMFs across censoring and weighting combinations |
| `bmf_threshold`, `family_sensitivity` | Threshold and methodological sensitivity summaries |

Use
[`help("bmf_compare", package = "chopin.BMF")`](https://FlorenceMounier.github.io/chopin.BMF/reference/bmf_compare.md)
for descriptions of the variables, units and analytical conventions.

## Requirements and source data

- R **\>= 4.1** and `dplyr` **\>= 1.1.1**.
- Validated `chopin.data` **0.1.0**, supplying the original chemical,
  biological and taxonomic observations.
- The Git-pinned `Btrait` package and the supplied [Gogina reference
  workbook](https://FlorenceMounier.github.io/chopin.BMF/inst/extdata/Gogina_data-2021-0002-01.xlsx).
- Pandoc and the declared R packages for Word manuscript generation.

The `Remotes` field in
[DESCRIPTION](https://FlorenceMounier.github.io/chopin.BMF/DESCRIPTION)
records the required Git commits. The preflight verifies the installed
source package versions and the SHA-256 checksum of the reference
workbook. A matching version number alone does not establish source-data
identity.

## Full analytical rebuild

The full workflow requires the **complete source repository**, not just
an installed R package. The build scripts, reference inputs and
manuscript sources are not all included in a standard package
installation.

### 1. Obtain the source repository

Use the versioned source archive associated with the study once it is
published. For development, clone the repository or extract the supplied
source ZIP.

``` bash
git clone https://github.com/FlorenceMounier/chopin.BMF.git
cd chopin.BMF
```

Open `chopin.BMF.Rproj` and run the following commands from the project
root (the directory containing `DESCRIPTION` and `data-raw/`).

### 2. Install dependencies

Only install missing packages. Avoid unnecessary dependency upgrades in
an already validated environment.

``` r

# Read package requirements directly from DESCRIPTION.
fields <- read.dcf(
  "DESCRIPTION", fields = c("Depends", "Imports", "Suggests")
)
required <- trimws(unlist(strsplit(paste(fields, collapse = ","), ",",
                                   fixed = TRUE)))
required <- trimws(sub("[[:space:]]*\\(.*\\)$", "", required))
required <- setdiff(required, c("R", "chopin.data", "Btrait"))
required <- unique(c(required, "remotes", "roxygen2"))
missing <- required[!vapply(required, requireNamespace,
                            logical(1), quietly = TRUE)]
if (length(missing)) install.packages(missing)

# Dependency pins are read from DESCRIPTION.
pins <- trimws(strsplit(
  read.dcf("DESCRIPTION", fields = "Remotes")[1, 1],
  ",", fixed = TRUE
)[[1]])
```

Choose **one** of the following source-data routes:

**A. Exact validated local source** — use the extracted `chopin.data`
source matching the BMF checksum manifest. Adapt the path to your
computer.

``` r

source_dir <- "C:/path/to/extracted/chopin.data"

remotes::install_local(
  source_dir, dependencies = FALSE,
  upgrade = "never", force = TRUE
)

remotes::install_github(
  pins[startsWith(pins, "EMODnet/Btrait@")],
  upgrade = "never"
)
```

Restart R after installation, then set the local source location in the
new session before rebuilding:

``` r

Sys.setenv(
  CHOPIN_DATA_SOURCE_DIR = normalizePath("C:/path/to/extracted/chopin.data")
)
```

In this mode, the preflight compares validated local source-file hashes
and the corresponding installed R data objects.

**B. Pinned GitHub sources** — use the commits recorded in DESCRIPTION
if the required repositories and commits are accessible.

``` r

pak::pak(pins)
```

Restart R and clear any previous local-source override:

``` r

Sys.unsetenv("CHOPIN_DATA_SOURCE_DIR")
```

On macOS, graphical dependencies of `Btrait` may require
[XQuartz](https://www.xquartz.org/).

### 3. Run the analytical pipeline

The reference settings are defined in
[`data-raw/00_CHOPIN_config.R`](https://FlorenceMounier.github.io/chopin.BMF/data-raw/00_CHOPIN_config.R):
`SOLE_SEASON = "autumn"` and `SAVE_TO_PACKAGE = TRUE`.

In a fresh session (with the source-data route configured as above):

``` r

source("data-raw/00_RUN_ALL_FROM_SCRATCH.R")
readLines("results/BUILD_COMPLETE")
```

The launcher archives previously generated outputs, verifies input
integrity, runs the numbered analytical stages in their required order,
performs post-run consistency checks and records a reproducibility
manifest. Do not run the scripts alphabetically or reuse an incomplete
build.

A successful `BUILD_COMPLETE` marker confirms completion of the
pipeline, not independent scientific approval. See [Validation and
provenance](#validation-and-provenance).

### 4. Document, test and install

``` r

devtools::document()
devtools::test()
devtools::check(document = FALSE)
```

Expected: all tests pass, **0 errors, 0 warnings, 0 notes**.

Restart R before installing the updated local package:

``` r

devtools::install(
  upgrade = "never",
  dependencies = FALSE,
  build_vignettes = FALSE
)
```

### 5. Render the scientific documents

Restart R again so that the manuscripts use the newly installed
datasets. Compile the supplementary information **before** the main
manuscript.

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

These commands generate the two Word documents using the templates and
bibliography in `manuscript/`. Supplementary table and figure numbering
in the article is generated from the SI source. Open both documents,
update the Word fields (Ctrl+A, F9), and review figures, tables,
cross-references and editorial placeholders before submission.

## Package architecture and reproducibility

![Package workflow showing version-controlled inputs, analytical
pipeline, outputs and scientific
reporting](reference/figures/conceptual_workflow.png)

Package workflow showing version-controlled inputs, analytical pipeline,
outputs and scientific reporting

*Conceptual view of the analytical workflow. The figure is a simplified
overview; the current execution order is specified by the launcher and
[CODE_ORGANISATION.md](https://FlorenceMounier.github.io/chopin.BMF/CODE_ORGANISATION.md),
including stages 12 and 13.*

### Repository contents

| Path | Purpose |
|:---|:---|
| [R/](https://FlorenceMounier.github.io/chopin.BMF/R/) | Reusable analytical functions and dataset documentation |
| `data/`, [man/](https://FlorenceMounier.github.io/chopin.BMF/man/) | Generated R datasets and help pages |
| [data-raw/](https://FlorenceMounier.github.io/chopin.BMF/data-raw/) | Central configuration, ordered rebuild stages and validation |
| [tests/testthat/](https://FlorenceMounier.github.io/chopin.BMF/tests/testthat/) | Unit and integration tests |
| [inst/extdata/](https://FlorenceMounier.github.io/chopin.BMF/inst/extdata/) | Reference prey-mass workbook, audit dictionary and chemical labels |
| `results/` | Derived analytical datasets, sensitivity analyses and provenance |
| [manuscript/](https://FlorenceMounier.github.io/chopin.BMF/manuscript/) | R Markdown documents, templates, bibliography and generated illustrations |
| `archive/` | Validated regression snapshots and earlier analytical outputs |
| [dev/](https://FlorenceMounier.github.io/chopin.BMF/dev/) | Internal maintenance instructions and documentation diagrams |

### Analytical pipeline

The full analytical sequence is defined in
[`00_RUN_ALL_FROM_SCRATCH.R`](https://FlorenceMounier.github.io/chopin.BMF/data-raw/00_RUN_ALL_FROM_SCRATCH.R).
It runs these stages:

| Stages | Responsibility |
|:---|:---|
| 00 | Preflight, source verification and configuration |
| 01–03 | Chemical preparation, diet reconstruction and BMF estimation |
| 03b–09 | Supporting analyses: zero-compatible contrasts, gamma/lognormal comparison, sampling inventory, mass quantiles, prey representation and HBCDD bounds |
| 13 | Combined summary of separately evaluated sensitivity scenarios |
| 10 | Source and result consistency checks against validated snapshots |
| 12 | Descriptive isotope protocol inventory, independent of BMF calculations |
| 11 | Source/output fingerprints and reproducibility records |

The two conceptual illustrations in this README are generated
programmatically by
[dev/01_CHOPIN_conceptual_diagrams.R](https://FlorenceMounier.github.io/chopin.BMF/dev/01_CHOPIN_conceptual_diagrams.R).
They describe the research framework rather than measured data.

For developers:

- [Code
  organisation](https://FlorenceMounier.github.io/chopin.BMF/CODE_ORGANISATION.md)
  — responsibilities, inputs, outputs and tests.
- [Maintenance and release
  workflow](https://FlorenceMounier.github.io/chopin.BMF/dev/0-dev_history.Rmd)
  — executable operational notebook.
- [NEWS](https://FlorenceMounier.github.io/chopin.BMF/NEWS.md) — changes
  by version.
- [Migration
  notes](https://FlorenceMounier.github.io/chopin.BMF/MIGRATION_NOTES.md)
  and [final
  review](https://FlorenceMounier.github.io/chopin.BMF/FINAL_REVIEW.md)
  — historical migration and validation records.

Do not edit generated RDA, CSV or Word files to change scientific
results; modify the corresponding source files and regenerate the
relevant outputs.

## Validation and provenance

The analytical pipeline records source-data checks, SHA-256 fingerprints
of source and derived files, dependency versions, the R session and the
Git state. It also checks the 384 BMF estimates and 1,344 sensitivity
values against the locally validated 0.2.0.9001 reference snapshot.
These are regression checks, not independent scientific replication.

### Key diagnostics

| File in `results/` | What it documents |
|:---|:---|
| `reviewer_checks/03_validation_summary.csv` | Input and output reference counts |
| `reviewer_checks/BMF_validated_9001_vs_revision.csv` | Comparison with validated BMFs |
| `reviewer_checks/cross_sensitivity_validated_9001_vs_revision.csv` | Comparison of scenario values |
| `reviewer_checks/BMF_cross_sensitivity_summary.csv` | Compound-specific robustness |
| `gamma_vs_lognormal/aic_summary.csv` | Paired fit diagnostics |
| `diet_mass_coverage.csv` | Estimated mass coverage of retained dietary taxa |
| `provenance/` | Source/output fingerprints, dependency and Git provenance |

### Check the recorded files

``` r

verify_hashes <- function(manifest) {
  h <- readr::read_csv(manifest, show_col_types = FALSE)
  stopifnot(
    nrow(h) > 0L,
    !anyNA(h$file), !anyNA(h$sha256),
    !anyDuplicated(h$file),
    all(file.exists(h$file))
  )
  sha <- vapply(h$file, function(f) {
    digest::digest(f, algo = "sha256", file = TRUE)
  }, character(1))
  changed <- h$file[unname(sha) != h$sha256]
  if (length(changed)) print(changed)
  stopifnot(length(changed) == 0L)
}

verify_hashes("results/provenance/source_hashes.csv")
verify_hashes("results/provenance/output_hashes.csv")

readr::read_csv("results/provenance/chopin_data_version.csv",
                show_col_types = FALSE)
readr::read_csv("results/provenance/git_provenance.csv",
                show_col_types = FALSE)
```

Generate the README from its source before a final analytical rebuild.
If tracked source files have subsequently changed, review all
differences and follow the maintenance workflow before refreshing the
manifest. Do not regenerate hashes merely to hide an unexpected result
difference. The Git commit recorded during generation may differ from
the later commit containing these outputs; the exact published source is
identified by its release tag and archived DOI.

## Archival and release procedure

A publication release requires a clean rebuild, scientific review,
successful tests and R CMD check, final manuscript renders and verified
provenance. The version must be set in DESCRIPTION **before** the final
rebuild.

The complete tagged repository, including the analytical scripts and
source materials required for reproduction, is intended for permanent
archiving in Zenodo, subject to redistribution rights. The
version-specific DOI will identify the exact published analytical
release. Subsequent revisions should be archived as new versions.

Detailed commands for internal development, validation, GitHub and
release preparation are available in the [maintenance
notebook](https://FlorenceMounier.github.io/chopin.BMF/dev/0-dev_history.Rmd).

## Citation and availability

| Resource | Availability |
|:---|:---|
| Analysis code and derived data | [chopin.BMF GitHub repository](https://github.com/FlorenceMounier/chopin.BMF) |
| CHOPIN observational datasets | [Recherche Data Gouv — DOI: 10.57745/BWBTQ1](https://doi.org/10.57745/BWBTQ1) |
| Source-data R package | [chopin.data GitHub repository](https://github.com/FlorenceMounier/chopin.data); validated version 0.1.0 |
| Analysis software release | Version 0.2.0 |
| Permanent source-code archive | Software Heritage identifier (SWHID) to be added after archival |
| Research software record | HAL INRAE identifier to be added after deposit |
| Research article and data descriptor | Publication references to be completed when available |

### Citing the software

If you use `chopin.BMF` in your research, please cite the software
version used to generate your results.

The recommended software citation can be obtained directly from R:

``` r

citation("chopin.BMF")
```

Citation metadata are also provided in the
[CITATION.cff](https://FlorenceMounier.github.io/chopin.BMF/CITATION.cff)
file.

### Citing the source data

The underlying CHOPIN observational datasets should be cited separately
from the analytical software, using their persistent DOI:

<https://doi.org/10.57745/BWBTQ1>

## License

The analysis code is distributed under the MIT License; see
[LICENSE](https://FlorenceMounier.github.io/chopin.BMF/LICENSE). Source
observations from `chopin.data` and third-party datasets remain subject
to their own licensing and attribution requirements.

The unmodified reference workbook `Gogina_data-2021-0002-01.xlsx` is
from Gogina, Zettler and Zettler (2021), \*Dataset of weight-to-weight
conversion factors for benthic macrofauna of the Baltic and the North
Seas (Data release 2),
[doi:10.12754/data-2021-0002-01](https://doi.org/10.12754/data-2021-0002-01),
licensed under [CC BY
4.0](https://creativecommons.org/licenses/by/4.0/).
