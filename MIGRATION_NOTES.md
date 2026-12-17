# Migration to chopin.data 0.1.0 — 17 December 2026

> Historical migration notes for version 0.2.0.9000. The final review
> was conducted in version 0.2.0.9002 (see FINAL_REVIEW.md). These
> development versions were subsequently consolidated into the stable
> publication version 0.2.0.

**Development candidate 0.2.0.9000. This source project has not been
executed in R.** No new RDA, BMF, figures or Word manuscript outputs are
claimed to be validated. The previous results are preserved separately
in the archive/pre_migration directory, excluded from the build. Do not
copy them into active output folders. The original source packages are
unchanged.

## Before running

- Use the exact supplied chopin.data(7).zip source snapshot (HEAD
  83efb1fb3ad1a3d01444009eb272106cf11613ec). Local route: install from
  the extracted source directory and set CHOPIN_DATA_SOURCE_DIR to that
  directory. The preflight compares its SHA-256 files and installed data
  objects. Remote route: install the pinned commit in DESCRIPTION, but
  its availability on GitHub has not been verified.
- Keep Btrait pinned to the original commit; verify installed RemoteSha.
- Run in a fresh R session with the project root open, without loading
  an old chopin.BMF.
- Do not modify the scientific configuration for the first rebuild.

## What changed

- The canonical long chemistry and full sample keys now drive the
  analysis. Keep all analytical records with statuses and original
  values, then select available measurements for fitting, carrying
  individual LOQs through lipid normalization. Use chopin.data’s
  conversion and deterministic substitution functions.
- G0 uses individual mean wet mass for the descriptive pool biometrics.
  G1/G2 are not introduced into the BMF analysis. The chemistry record
  inventory is compound-specific, and uses the full key.
- Digestive observations use eligible_prey; the selection feeds both
  dietary reconstruction and the inventory. Literature masses, taxonomic
  priority, siphon coefficient and reference weighting remain the
  previous scientific choices.
- Internal shared functions handle ratios, means, censoring likelihood
  and diet-weighted aggregation. The HBCDD analysis reuses the saved
  gamma fit from the main analysis. Specialized sensitivity analyses
  remain separate scripts.
- The isotope inventory reports source/protocol/tissue; no second
  normalization, cross-project pooling, or isotopic covariate is
  introduced.
- Preflight checks exact source provenance; postrun checks source
  records, statuses, normalized values, scenario bounds, diet weights
  and BMF key grid, plus a historical comparison. The launcher archives
  prior outputs rather than mixing them with a new run. BUILD_COMPLETE
  is written only at the end of the full run.
- Manuscript methods updated for the source contract. Quantitative
  prose, discussion and abstract still require review against new
  results, even if knitting succeeds.
- Automated tests are supplied but have not been run. Documentation
  dimensions are deliberately not fixed before rebuild. NAMESPACE and
  DESCRIPTION updated; R CMD check and a locked environment remain to
  validate.

## Expected diagnostic reference (independent CSV audit, not R output)

60 samples; 3,120 chemical records; 2,790 available, 330 missing, 1,132
censored, 6 positive flagged estimated. 32 retained compounds (19 PCB, 3
HBCDD, 10 PFAS). 347 eligible dietary records in 124 fish, 26 taxonomic
labels, 1,509 prey. 384 BMF scenario-method rows (including potentially
undefined ratios). With historical dietary weights, 33 of 288
deterministic BMF rows differ; PFTeDA crosses unity for UB/equal. New
MLE estimates and biomass weights must be recomputed and reviewed.

## Rebuild and validation

Read the README’s migration instructions. After running the full
launcher and reviewing diagnostic outputs, use devtools::document(),
devtools::test(), devtools::check() and install the local result.
Restart R before manuscript rendering; both Rmd files check that the
installed BMF result matches the newly generated data. Review all
hard-coded quantitative statements. Do not tag or publish before the
scientific/reproducibility review.

## Local checks completed for the delivered candidate

The 45 source-file hashes in the supplied data snapshot match. The
independent Python CSV analysis reproduced the earlier diagnostic
exactly (288 matched rows, 33 changed). The 22 active R source/test
files were checked for balanced quotes and delimiters and the launcher
paths were checked. This is **not** R parsing, execution, testthat or R
CMD check. The package source ZIP intentionally omits the original .git
history; integrate the changed tree into a new branch of your own
repository after validation. The historical archive contains all 31
previous RDA objects.
