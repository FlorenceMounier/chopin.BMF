# Final-review candidate 0.2.0.9002

> Historical review report. The validated development version 0.2.0.9002
> was subsequently consolidated into the stable publication version
> 0.2.0.

The supplied 0.2.0.9001 package was rebuilt locally (50 passing
expectations, R CMD check 0 errors / 0 warnings / 0 notes, Article and
Article_SI both knitted). Prior to changes, all 240 output fingerprints
were verified; only Article_SI.Rmd differed among the 50 tracked source
files (the PFBA correction). The README.html ignore fix was applied
after that manifest. The source and outputs are preserved under
archive/validated_0.2.0.9001. The old 0.2.0.9000 reference remains
intact.

## Independent result review (locally generated 0.2.0.9001)

- 3,120 long chemical records; 2,790 available; 32 retained compounds
  (19 PCB, 3 HBCDD, 10 PFAS); 20 exclusions, all PFAS. PFBA had 100%
  censoring in both compartments; it is now listed in the chemical
  inventory.
- 10 autumn G0 chemistry pools, 98 individual biometric observations; 50
  benthic pools; 347 retained digestive observations, 124 fish and 26
  taxon designations. G1/G2 and isotope observations remain excluded
  from BMF.
- All 384 BMFs matched the validated 0.2.0.9000 run with maximum
  absolute numerical difference 2.22e-16; maximum component differences
  2.27e-13.
- 480 groups per distribution: 36 fitted, 43 insufficient data, 401 not
  needed. Among 36 comparable AIC pairs, 33 favoured gamma, 3 lognormal,
  30 had absolute difference \<2; all 6 others favoured gamma. Model
  comparison does not imply absolute adequacy.
- Across 1,344 separately tested scenario values for 32 compounds: 3
  always above unity, 7 always below, 22 method-dependent. Ranges do not
  represent confidence intervals and are not factorial scenarios.
- Mass coverage of 100% means all retained taxa have estimated masses.
  Taxonomic match quality: 10 perfect (53.66% of estimated biomass), 2
  high (19.38%), 5 moderate (13.95%) and 9 low (13.02%). Dietary weights
  are proxies, not measured contaminant intake.

## Changes in this candidate

Internal analytical functions and existing tests were divided by purpose
without changing their bodies. New tests cover chemical inventory and
AIC reporting, negative cases and derived-data contracts. The paired AIC
summary is exported and used in manuscript prose and a supplementary
table. A compound-level cross-sensitivity table is added. Chemical
names/CAS labels are externalised to a checked table: canonical
identifiers/family come from chopin.data, and exclusions from actual
analytical decisions. The source lacks CAS/name metadata, so the
descriptive labels remain publication metadata; CAS check digits are
validated. A transcription error in PFDS was corrected from 355-77-3 to
335-77-3 (PubChem CID 67636,
<https://pubchem.ncbi.nlm.nih.gov/compound/67636>); PFBA was previously
verified (CID 9777). The other chemical identities are carried forward,
not independently verified against laboratory standards.

The new postrun check compares all 384 ratios and both component
concentrations and all 1,344 scenario values to hash-verified 0.2.0.9001
references. Archived outputs are not copied into active folders.

## Remaining release gates

R is unavailable in the review environment; this candidate is not yet a
validated release. Rebuild, document, test, check, reinstall and
rerender both Rmds. Expect the same numerical results and 0/0/0 check,
with more than 50 expectations. Check the new tables and refreshed Word
field references; the user must approve the scientific wording, check
citations and chemical nomenclature, and provide permanent DOI/tag
information. Draft labels remain until that approval. No DOI or
publication release was invented. The manuscript’s availability text
explicitly flags identifiers still to be supplied.

Source and output manifests are rebuilt by stage 11. New checks track
.Rbuildignore/.gitignore, the labels CSV and code-organisation
documentation. Any change to tracked source after a rebuild requires a
fresh final manifest; use the complete rebuild for release. Keep
0.2.0.9002 as a candidate until it has passed locally; only then set a
stable version, update version guards and rebuild.
