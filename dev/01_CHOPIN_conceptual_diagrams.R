# CHOPIN documentation diagrams (not analytical outputs).
# Run from the repository root: source("dev/01_CHOPIN_conceptual_diagrams.R")
# Base R writes editable SVG; rsvg converts the same SVG to PNG and PDF.
# Install rsvg once if needed: install.packages("rsvg")
# Edit labels, coordinates and colours in the two scene definitions below.

local({
  stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
  if (!requireNamespace("rsvg", quietly = TRUE)) {
    stop("Install rsvg first: install.packages('rsvg')")
  }
  out_dir <- file.path("man", "figures")
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
  width <- 1600L
  height <- 970L

  # Scene record types (coordinates in SVG units, origin at top left):
  # R|x|y|width|height|radius|fill|stroke
  # T|x|y|size|colour|weight|anchor|label
  # P|SVG path|colour|stroke width|arrow yes/no
  # Avoid the pipe character inside labels; it is the field separator.
  escape_xml <- function(x) {
    x <- gsub("&", "&amp;", x, fixed = TRUE)
    x <- gsub("<", "&lt;", x, fixed = TRUE)
    gsub(">", "&gt;", x, fixed = TRUE)
  }
  render_scene <- function(scene, name) {
    rows <- strsplit(trimws(scene), "\n", fixed = FALSE)[[1L]]
    fields <- strsplit(rows, "|", fixed = TRUE)
    elements <- vapply(fields, function(z) {
      switch(z[1L],
        R = sprintf('<rect x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" stroke="%s" stroke-width="1.5"/>',
                    z[2], z[3], z[4], z[5], z[6], z[7], z[8]),
        T = sprintf('<text x="%s" y="%s" font-size="%s" fill="%s" font-weight="%s" text-anchor="%s">%s</text>',
                    z[2], z[3], z[4], z[5], z[6], z[7], escape_xml(z[8])),
        P = sprintf('<path d="%s" fill="none" stroke="%s" stroke-width="%s"%s/>',
                    z[2], z[3], z[4], if (z[5] == "yes") ' marker-end="url(#arrow)"' else ""),
        stop("Unknown scene record: ", z[1L])
      )
    }, character(1))
    svg <- c(sprintf('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Arial, Liberation Sans, sans-serif">', width, height, width, height),
      '<defs><marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="4" markerHeight="4" orient="auto-start-reverse"><path d="M 0 0 L 10 5 L 0 10 Z" fill="#173646"/></marker></defs>',
      elements, '</svg>')
    stem <- file.path(out_dir, name)
    svg_file <- paste0(stem, ".svg")
    writeLines(enc2utf8(svg), svg_file, useBytes = TRUE)
    rsvg::rsvg_png(svg_file, file = paste0(stem, ".png"), width = 2400)
    rsvg::rsvg_pdf(svg_file, file = paste0(stem, ".pdf"))
    message("Created SVG, PNG and PDF: ", stem)
  }

  scientific <- r"(
R|0|0|1600|970|0|#FFFFFF|none
R|48|33|8|66|4|#126D75|none
T|70|62|39|#173646|700|start|CHOPIN / Scientific framework
T|70|96|23|#4B626E|400|start|Field-based biomagnification factors in juvenile common sole (Solea solea) — Seine estuary, France
R|48|114|1504|36|8|#E7F1F3|none
T|800|139|20|#173646|700|middle|PCBs and HBCDD: lipid-weight basis   /   PFAS: dry-weight basis
R|48|172|470|143|14|#EEF5FA|#C6D9DB
R|48|172|7|143|3|#286487|none
T|70|207|25|#286487|700|start|Juvenile sole chemistry
T|70|240|21|#263F49|400|start|Contaminant concentrations
T|70|269|21|#263F49|400|start|Whole-body biological pools
R|565|172|470|143|14|#F1F8F8|#C6D9DB
R|565|172|7|143|3|#126D75|none
T|587|207|25|#126D75|700|start|Benthic prey chemistry
T|587|240|21|#263F49|400|start|Contaminant concentrations
T|587|269|21|#263F49|400|start|Chemically characterised prey species
R|1082|172|470|143|14|#F0F6F1|#C6D9DB
R|1082|172|7|143|3|#39735B|none
T|1104|207|25|#39735B|700|start|Diet observations
T|1104|240|20|#263F49|400|start|Stomach contents + reference prey masses
T|1104|269|20|#263F49|400|start|Btrait and Gogina et al.
P|M 283 315 V 342|#126D75|3|yes
P|M 800 315 V 342|#126D75|3|yes
P|M 1317 315 V 342|#126D75|3|yes
R|48|350|470|142|14|#EEF5FA|#C6D9DB
R|48|350|7|142|3|#286487|none
T|70|385|25|#286487|700|start|Predator concentration
T|70|418|21|#263F49|400|start|C_sole: mean by compound
T|70|447|21|#263F49|400|start|Censoring scenarios where applicable
R|565|350|470|142|14|#F1F8F8|#C6D9DB
R|565|350|7|142|3|#126D75|none
T|587|385|25|#126D75|700|start|Prey concentration
T|587|418|21|#263F49|400|start|Species means, then equal-species
T|587|447|21|#263F49|400|start|mean within each phylum
R|1082|350|470|142|14|#F0F6F1|#C6D9DB
R|1082|350|7|142|3|#39735B|none
T|1104|385|25|#39735B|700|start|Diet weights
T|1104|418|20|#263F49|400|start|Phylum-level proportions
T|1104|447|20|#263F49|400|start|Equal, numerical and biomass weighting
P|M 800 492 V 526|#126D75|3|yes
P|M 1317 492 V 526|#126D75|3|yes
R|565|534|987|120|14|#E5F2F1|#A6C8C5
T|589|570|27|#126D75|700|start|Operational dietary denominator
T|589|608|23|#173646|700|start|C_diet = weighted mean of phylum concentrations
T|589|636|20|#4B626E|400|start|Weights renormalised over phyla with available finite concentrations.
P|M 283 492 V 688|#126D75|3|yes
P|M 1058 654 V 688|#126D75|3|yes
R|48|696|1504|115|14|#FFF4E4|#D9BC91
T|72|735|32|#9C5C20|700|start|Operational BMF = C_sole / C_diet
T|72|772|22|#263F49|400|start|Compound-specific, concentration-normalised ratio; not a direct measure of uptake or transfer efficiency.
R|48|829|1504|88|14|#F0EDF7|#D3CCE3
T|72|860|24|#67578D|700|start|Methodological sensitivity
T|72|890|19|#263F49|400|start|Censoring & distribution  ·  Zero-safe contrasts  ·  Prey-mass quantiles  ·  Leave-one-prey-out  ·  Seasonal prey chemistry  ·  HBCDD bounds
T|48|947|17|#4B626E|400|start|Conceptual illustration of the analytical method — no measured values or inferred causal pathways shown.
)"

  architecture <- r"(
R|0|0|1600|970|0|#FFFFFF|none
R|48|33|8|66|4|#126D75|none
T|70|62|39|#173646|700|start|chopin.BMF / Package architecture
T|70|96|23|#4B626E|400|start|From version-controlled source observations to documented analyses and scientific archiving
R|48|117|1504|54|10|#E8F0F3|none
T|800|151|23|#173646|700|middle|00_RUN_ALL_FROM_SCRATCH.R  •  Central configuration and sequential analytical rebuild
R|48|198|320|560|14|#EEF5FA|#CBD7DD
R|48|198|320|54|12|#286487|none
T|64|233|24|#FFFFFF|700|start|01  Inputs
R|400|198|464|560|14|#EEF7F6|#CBD7DD
R|400|198|464|54|12|#126D75|none
T|416|233|24|#FFFFFF|700|start|02  Analytical pipeline
R|896|198|320|560|14|#F1EFF7|#CBD7DD
R|896|198|320|54|12|#67578D|none
T|912|233|24|#FFFFFF|700|start|03  Outputs
R|1248|198|304|560|14|#FFF5E9|#CBD7DD
R|1248|198|304|54|12|#9C5C20|none
T|1264|233|24|#FFFFFF|700|start|04  Reporting
P|M 371 470 H 394|#173646|3|yes
P|M 867 470 H 890|#173646|3|yes
P|M 1219 470 H 1242|#173646|3|yes
R|62|270|292|116|10|#FFFFFF|#D4DEE2
T|76|298|22|#286487|700|start|chopin.data
T|76|324|19|#263F49|400|start|Chemistry, stomach contents
T|76|349|19|#263F49|400|start|and sample metadata
R|62|400|292|116|10|#FFFFFF|#D4DEE2
T|76|428|22|#286487|700|start|Prey-mass references
T|76|454|19|#263F49|400|start|Btrait (pinned commit)
T|76|479|19|#263F49|400|start|Gogina workbook (SHA-256)
R|62|530|292|104|10|#FFFFFF|#D4DEE2
T|76|558|22|#286487|700|start|Configuration
T|76|584|19|#263F49|400|start|Pinned dependencies
T|76|609|19|#263F49|400|start|Analysis settings
R|414|270|436|86|10|#FFFFFF|#D4DEE2
T|428|298|22|#126D75|700|start|00  Preflight
T|428|324|19|#263F49|400|start|Environment, inputs and dependency checks
R|414|366|436|132|10|#FFFFFF|#D4DEE2
T|428|394|22|#126D75|700|start|01–03  Main analyses
T|428|420|19|#263F49|400|start|Contaminant processing and censoring
T|428|445|19|#263F49|400|start|Diet reconstruction
T|428|470|19|#263F49|400|start|Operational BMF estimation
R|414|508|436|142|10|#FFFFFF|#D4DEE2
T|428|536|22|#126D75|700|start|03b–09  Supporting analyses
T|428|562|19|#263F49|400|start|Zero-safe and distribution comparisons
T|428|587|19|#263F49|400|start|Sample inventory, prey-mass quantiles
T|428|612|19|#263F49|400|start|Prey exclusion, season and HBCDD bounds
R|414|660|436|84|10|#FFFFFF|#D4DEE2
T|428|688|22|#126D75|700|start|10–11  Provenance
T|428|714|19|#263F49|400|start|Post-run checks and reproducibility manifest
R|910|270|292|102|10|#FFFFFF|#D4DEE2
T|924|298|22|#67578D|700|start|data/
T|924|324|19|#263F49|400|start|Documented R datasets
R|910|384|292|103|10|#FFFFFF|#D4DEE2
T|924|412|22|#67578D|700|start|results/
T|924|438|19|#263F49|400|start|Analyses, audits and
T|924|463|19|#263F49|400|start|sensitivity results
R|910|499|292|103|10|#FFFFFF|#D4DEE2
T|924|527|22|#67578D|700|start|manuscript/
T|924|553|19|#263F49|400|start|Generated figures
T|924|578|19|#263F49|400|start|and tables
R|910|614|292|130|10|#FFFFFF|#D4DEE2
T|924|642|22|#67578D|700|start|results/provenance/
T|924|668|19|#263F49|400|start|Source fingerprints
T|924|693|19|#263F49|400|start|Dependency and R versions
T|924|718|19|#263F49|400|start|Git state at generation
R|1262|270|276|95|10|#FFFFFF|#D4DEE2
T|1276|298|22|#9C5C20|700|start|Supplementary material
T|1276|324|19|#263F49|400|start|Article_SI.Rmd
P|M 1400 365 V 378|#9C5C20|3|yes
R|1262|386|276|95|10|#FFFFFF|#D4DEE2
T|1276|414|22|#9C5C20|700|start|Main manuscript
T|1276|440|19|#263F49|400|start|Article.Rmd
R|1262|494|276|95|10|#FFFFFF|#D4DEE2
T|1276|522|22|#9C5C20|700|start|README
T|1276|548|19|#263F49|400|start|Documentation and guide
R|1262|602|276|142|10|#FFFFFF|#D4DEE2
T|1276|630|22|#9C5C20|700|start|GitHub + Zenodo
T|1276|656|19|#263F49|400|start|Tagged source archive
T|1276|681|19|#263F49|400|start|Version-specific DOI
T|1276|706|19|#263F49|400|start|(when deposited)
R|48|785|1504|125|14|#E9F1F3|#C4D5DC
T|72|821|26|#173646|700|start|Reproducibility and validation
T|72|858|21|#126D75|700|start|Pinned inputs
T|72|887|17|#4B626E|400|start|Git commits and workbook checksum
T|452|858|21|#126D75|700|start|Scripted rebuild
T|452|887|17|#4B626E|400|start|Preflight and post-run checks
T|832|858|21|#126D75|700|start|Package checks
T|832|887|17|#4B626E|400|start|R CMD check and GitHub Actions
T|1212|858|21|#126D75|700|start|Versioned release
T|1212|887|17|#4B626E|400|start|Tagged source and DOI
T|48|947|17|#4B626E|400|start|Documentation diagram — release and archive identifiers are assigned when a version is formally deposited.
)"

  render_scene(scientific, "scientific_framework")
  render_scene(architecture, "conceptual_workflow")
})
