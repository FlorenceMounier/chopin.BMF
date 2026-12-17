# Changelog

## chopin.BMF 0.2.0.9002 (final-review candidate)

- Organise internal functions and tests by scientific responsibility,
  with documented contracts.
- Generate the supplementary chemical inventory from current decisions,
  canonical compound identifiers and an explicit names/CAS lookup;
  include PFBA and correct the PFDS CAS transcription error.
- Export paired AIC summary and report it in the main manuscript and SI.
- Check all 384 BMFs and 1,344 sensitivity scenario values against the
  locally validated 0.2.0.9001 snapshot.
- Preserve previous rendered manuscripts and result fingerprints; no
  change to the G0 reference estimand.

### Manuscript and publication preparation

- Adapted the manuscript and supplementary information to Marine
  Pollution Bulletin requirements.
- Adopted the Elsevier Harvard citation style.
- Updated the abstract and quantitative highlights.
- Added a declaration of generative AI use.
- Added vector PDF exports of the main analytical figures.
- Added a reproducible graphical abstract based on compound-specific
  classification stability.
- Improved the schematic study-area map for publication, preserving the
  original source map.
- Extended reproducibility tracking to publication assets and graphical
  outputs.
- No changes to the scientific calculations or reference BMF estimates.

## chopin.BMF 0.2.0.9001

- Final review: individual G0 biometric summaries and empirical central
  68% quantiles; chemical pools unchanged.
- Clarify dry matter percentage and censored-fit diagnostics,
  original-axis log-likelihood and AIC. Export audit dictionary and
  paired AIC comparisons.
- Correct dataset documentation and enable roxygen-managed NAMESPACE.
- Add cross-sensitivity summary, regression against the validated
  0.2.0.9000 BMFs, update manuscript sources.
- Local R rebuild and checks required.

## chopin.BMF 0.2.0.9000 (development candidate)

- Adapt analytical input to chopin.data 0.1.0 canonical long chemistry
  and sample metadata.
- Preserve analytical flags, missing records, original units, LOQs and
  provenance; use canonical normalization/substitution utilities.
- Correct G0 individual mass reference and apply eligible prey
  selection.
- Share the censored fit and BMF aggregation; reuse main gamma fit for
  HBCDD bounds.
- Add source snapshot checks, fresh-run isolation, isotope protocol
  inventory, historical comparison and testthat tests.
- Previous generated data and manuscript outputs archived, pending full
  R rebuild and validation.
