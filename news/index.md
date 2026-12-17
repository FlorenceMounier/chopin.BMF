# Changelog

## chopin.BMF 0.2.0

### Publication release

This release consolidates the validated development versions 0.2.0.9000,
0.2.0.9001 and 0.2.0.9002 and establishes the stable analytical
framework associated with the CHOPIN biomagnification manuscript.

It provides a reproducible workflow for estimating and assessing the
methodological sensitivity of field-based biomagnification factors in
juvenile common sole.

### Scientific workflow

- Consolidated the analytical workflow based on the canonical
  long-format chemical data and sample metadata provided by
  `chopin.data` 0.1.0.
- Retained age-0 juvenile common sole as the reference population for
  BMF estimation.
- Consolidated dietary reconstruction, prey-mass estimation,
  censored-data treatment and methodological sensitivity analyses.
- Generated the supplementary chemical inventory from current compound
  decisions, canonical identifiers and an explicit chemical names and
  CAS registry lookup.
- Included PFBA in the chemical inventory and corrected the PFDS CAS
  registry number transcription error.
- Exported paired AIC comparisons between gamma and lognormal
  distributions and incorporated their interpretation into the main
  manuscript and Supplementary Information.
- Preserved the reference G0 estimand and the scientific results of the
  validated 0.2.0.9001 analysis.

### Code architecture and documentation

- Organised internal functions and tests according to their scientific
  responsibilities.
- Clarified function contracts, analytical assumptions and
  responsibilities of individual processing stages.
- Improved package documentation and consistency between packaged
  datasets and their documented structures.
- Updated the README with the scientific framework, package architecture
  and reproducibility procedures.
- Reorganised the development history into an operational guide for
  package maintenance, validation and release preparation.

### Validation and reproducibility

- Verified all 384 BMF estimates and 1,344 separately evaluated
  sensitivity scenario values against the validated 0.2.0.9001 reference
  snapshot.
- Preserved historical analytical outputs, rendered manuscripts and
  reproducibility fingerprints.
- Consolidated source-data verification and fresh-run isolation.
- Extended SHA-256 fingerprinting to additional publication assets and
  generated graphical outputs.
- Improved Git provenance recording and validation procedures.
- Integrated graphical abstract generation into the complete analytical
  rebuild.
- Preserved the separation between analytical results and editorial or
  graphical modifications.

### Manuscript and publication materials

- Adapted the manuscript and Supplementary Information to the
  requirements of *Marine Pollution Bulletin*.
- Reorganised the Supplementary Information into thematic sections and
  improved its navigation.
- Adopted the Elsevier Harvard citation style.
- Improved the abstract and prepared quantitative highlights in a
  separate editable document.
- Updated dataset citations and data availability statements.
- Added a declaration of generative AI use.
- Added vector PDF exports of the main analytical figures while
  retaining raster exports for manuscript compilation.
- Added a reproducible graphical abstract based on compound-specific BMF
  classification stability.
- Improved the schematic study-area map for publication while preserving
  the original source map in `chopin.data`.
- Separated static publication assets from automatically generated
  figures.
- Removed obsolete files from version control and excluded locally
  compiled manuscript documents from Git tracking.

------------------------------------------------------------------------

## chopin.BMF 0.2.0.9001

### Scientific review

- Improved individual G0 biometric summaries, including empirical
  central 68% quantile ranges, without modifying the chemical pools.
- Clarified dry matter percentages and censored-distribution fitting
  diagnostics.
- Documented original-scale log-likelihood and AIC calculations.
- Added a dictionary describing the fit-audit variables and exported
  paired AIC comparisons.
- Added a cross-sensitivity summary combining the separately evaluated
  methodological scenarios.

### Package maintenance and validation

- Corrected dataset documentation to match the generated analytical
  objects.
- Enabled roxygen2-managed NAMESPACE generation.
- Added numerical regression checks against the validated 0.2.0.9000 BMF
  results.
- Updated the main manuscript and Supplementary Information.

------------------------------------------------------------------------

## chopin.BMF 0.2.0.9000

### Migration to chopin.data 0.1.0

- Adapted analytical inputs to the canonical long-format chemical
  architecture and separate sample metadata.
- Preserved analytical flags, missing records, reported values, original
  units, limits of quantification and provenance.
- Adopted the canonical concentration normalisation and substitution
  utilities provided by `chopin.data`.

### Scientific methods

- Corrected the individual mass reference for G0 juvenile sole.
- Applied explicit prey eligibility and taxonomic matching rules.
- Harmonised censored-distribution fitting and BMF aggregation.
- Reused the reference gamma fit in the analytical assessment of HBCDD
  bounds.

### Reproducibility and validation

- Added source snapshot and checksum verification.
- Implemented fresh-run isolation to prevent the reuse of outdated
  analytical outputs.
- Added an isotope protocol inventory, without incorporating isotopic
  data into BMF calculations.
- Added historical comparisons and testthat tests.
- Archived previous generated data and manuscript outputs to provide
  reference snapshots for subsequent validation.
