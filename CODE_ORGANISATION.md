# Code organisation and maintenance

The package follows the separation used in chopin.data: reusable
internal functions, documented derived data, numbered build stages and
focused tests. The scientific scope is one fixed autumn G0 predator–diet
study. Isotope records and other sole age classes are not BMF inputs.

## Internal R functions

| File | Responsibility |
|----|----|
| chopin-bmf-package.R | Package imports; data-mask global declarations |
| source_keys.R | Canonical sample/chemical keys; required-column and key checks |
| prepare_bmf_chemistry.R | Canonical observation validation, metadata joins, matrix-specific reference units and focus |
| prepare_diet_observations.R | Eligible digestive observations, minimum fish occurrence, taxonomic exclusions |
| summarise_g0_biometrics.R | Individual biometrics of selected chemistry pools |
| bmf_numeric.R | Finite means, safe ratios and weighted dietary mean |
| calc_bmfs.R | Shared species/phylum aggregation and three weighting schemes |
| fit_censored_group.R | Shared gamma/lognormal likelihood, conditionally imputed values and audit |
| summarise_aic_pairs.R | Paired AIC diagnostics without automatic model selection |
| build_chemical_inventory.R | Join publication labels, current decisions and canonical metadata |
| data.R | Roxygen documentation for the 31 generated datasets |

Core function bodies were preserved verbatim from the locally validated
revision; the new reporting helpers are separate. Do not copy
calculation code into the Rmds. The data-raw scripts source local
functions explicitly so that an older installed chopin.BMF cannot
contaminate the rebuild.

## Build stages

Use data-raw/00_RUN_ALL_FROM_SCRATCH.R from the package root. The
launcher archives populated generated directories before starting and
runs each stage in an independent environment. The numbering is
deliberately unchanged to preserve the established workflow.

| Stage | Principal inputs | Principal outputs and role |
|----|----|----|
| 00 config/preflight | installed chopin.data, local source checksums, Btrait, Gogina workbook | reference settings, source object checks, provenance |
| 01 chemistry | canonical chemistry and metadata | exclusions, available records, four censoring scenarios, fit audit, chemical inventory |
| 02 diet | digestive observations, taxonomy, reference masses | weights, mass matching and coverage, biometrics, siphon scenarios |
| 03 BMF | stages 01–02 | prey/phylum/diet BMFs, 384 reference-grid rows, weighting/censoring/siphon summaries |
| 03b zero-safe | BMF reference grid | bounded sensitivity metrics for valid zero ratios |
| 04 distribution | common gamma/lognormal fits from 01, diet weights, 03 BMFs | paired AIC and distributions, imputation and BMF sensitivity |
| 05 inventory | canonical sample metadata and dietary selection | sample inventory and QA |
| 06 mass | reference mass quantiles and chemical concentrations | deterministic prey-mass sensitivity |
| 07 species removal | reference chemistry and diet weights | leave-one-chemical-species-out scenarios |
| 08 season | reference imputation and autumn predator | exploratory prey-season scenarios |
| 09 HBCDD | compound-level observations and LOQs | analytical bounds and isomer diagnostic |
| 13 cross-sensitivity | all separately tested scenario results | keyed ranges and classification |
| 10 postrun checks | canonical inputs, outputs and both validated baseline snapshots | source/record, BMF and sensitivity regression checks |
| 12 isotope inventory | source isotope metadata | descriptive CHOPIN/CAPES protocol inventory only |
| 11 manifest | all source and derived files | source/output hashes and session information |

Stages 13, 10, 12 and 11 are intentionally run in that order. Do not run
stages alphabetically or from an arbitrary working directory.

## Tests

- test-chemistry-contract.R: canonical types/status, LOQ transformations
  and selected record counts.
- test-diet-selection.R and test-sole-biometrics.R: independent
  biological scope and key checks.
- test-bmf-numeric.R and test-bmf-calculation.R: synthetic edge cases,
  weighting and order of aggregation.
- test-censored-fit.R: fallback and likelihood on the original
  measurement scale.
- test-aic-summary.R and test-chemical-inventory.R: reporting success,
  missing metadata, duplicates and invalid comparisons.
- test-derived-results.R: complete package-level design, units,
  reference threshold counts, diet weights and fit statuses.

The original 50 passing expectations are preserved. Rebuild before
testing, since integration tests require the derived RDA data. The
postrun checks separately compare all 384 BMFs and their component
concentrations and 1,344 sensitivity values with the archived locally
validated run. These checks complement unit tests; they are not
independent scientific replication.

## Publication material

Canonical chemical identity and family are verified using
chopin.data::contam_info. The names, subgroup display and CAS lookup in
inst/extdata/chemical_inventory_labels.csv is publication-specific:
upstream metadata does not currently contain chemical common names/CAS.
Do not silently drop compounds or hand-mark exclusions. The rebuilt
chemical inventory is exported by stage 01 and used by the SI. Stage 04
exports aic_summary.csv; the Article and SI use it directly. The
cross-sensitivity table is read from stage 13. SI caption identifiers
are mapped dynamically by manuscript/SI_crossrefs.R. Refresh Word fields
when reviewing rendered documents.

Always change Rmd source rather than editing only a compiled DOCX. Do
not republish a generated document without rechecking the manifest and
replacing provisional statements/identifiers with verified release
information.
