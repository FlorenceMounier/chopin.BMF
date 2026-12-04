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
  # The scientific and architecture figures have different canvas heights.

  # Scene record types (coordinates in SVG units, origin at top left):
  # R|x|y|width|height|radius|fill|stroke
  # T|x|y|size|colour|weight|anchor|label
  # P|SVG path|colour|stroke width|arrow yes/no
  # I|symbol id|x|y|scale|colour (original vector artwork)
  # Avoid the pipe character inside labels; it is the field separator.
  escape_xml <- function(x) {
    x <- gsub("&", "&amp;", x, fixed = TRUE)
    x <- gsub("<", "&lt;", x, fixed = TRUE)
    gsub(">", "&gt;", x, fixed = TRUE)
  }
  # Vector illustrations are hand-defined SVG geometry; no external artwork.
  illustrations <- r"---(
<g id="sole" stroke-linejoin="round" stroke-linecap="round">
  <path d="M22 48 Q18 18 76 8 Q136 -3 174 38 Q190 54 176 69 Q137 104 76 89 Q28 83 22 56 L1 79 Q12 54 1 27 Z" fill="#bba37b" stroke="#625849" stroke-width="2.3"/>
  <path d="M24 45 Q45 1 103 5 Q158 8 179 40 M25 60 Q58 102 111 92 Q159 86 178 65" fill="none" stroke="#77664d" stroke-width="3"/>
  <path d="M38 31 Q66 14 114 17 M38 72 Q82 91 127 77" fill="none" stroke="#e9d7b4" stroke-width="2"/>
  <path d="M12 37 L25 51 L12 69 M34 51 Q93 44 154 54" fill="none" stroke="#8c7658" stroke-width="1.7"/>
  <path d="M132 45 Q125 59 141 66 L148 47" fill="#a18a69" stroke="#71634e" stroke-width="1.5"/>
  <path d="M172 52 Q180 53 183 49" fill="none" stroke="#665847" stroke-width="1.7"/>
  <g fill="#f2e7d0" stroke="#5d574b" stroke-width="1.4"><ellipse cx="158" cy="30" rx="6" ry="6"/><ellipse cx="170" cy="39" rx="6" ry="6"/></g><g fill="#263e43"><circle cx="160" cy="31" r="2.7"/><circle cx="172" cy="40" r="2.7"/></g>
  <g fill="#927853" opacity=".8"><ellipse cx="54" cy="37" rx="5" ry="3"/><ellipse cx="72" cy="65" rx="4" ry="3"/><ellipse cx="86" cy="28" rx="5" ry="3"/><ellipse cx="104" cy="55" rx="6" ry="4"/><ellipse cx="121" cy="29" rx="4" ry="3"/><ellipse cx="121" cy="73" rx="5" ry="3"/><ellipse cx="48" cy="59" rx="3" ry="2"/><ellipse cx="91" cy="77" rx="3" ry="2"/><ellipse cx="143" cy="38" rx="3" ry="2"/></g>
</g>
<g id="shell" stroke-linejoin="round" stroke-linecap="round">
  <path d="M47 6 C17 6 1 34 3 55 C22 69 70 70 94 54 C95 28 72 6 47 6Z" fill="#e6c998" stroke="#94754e" stroke-width="2"/>
  <g fill="none" stroke="#b08b5b" stroke-width="1.8"><path d="M47 8 Q14 30 10 54 M47 8 Q25 35 25 61 M47 8 Q39 38 40 65 M47 8 Q55 42 57 65 M47 8 Q70 34 74 61 M47 8 Q85 28 88 53 M10 44 Q48 58 86 44 M7 51 Q49 66 90 51"/></g>
  <ellipse cx="47" cy="9" rx="6" ry="3" fill="#f7e1b5"/>
</g>
<g id="worm" stroke-linecap="round" stroke-linejoin="round">
  <path d="M8 49 C26 8 53 75 82 43 S119 9 143 31" fill="none" stroke="#8d5d4e" stroke-width="19"/>
  <path d="M8 49 C26 8 53 75 82 43 S119 9 143 31" fill="none" stroke="#cf896e" stroke-width="14"/>
  <g stroke="#996c56" stroke-width="1.5" fill="none"><path d="M14 39 l-8 -7 M20 33 l-3 -9 M29 34 l5 -9 M38 40 l7 -7 M46 46 l4 -8 M55 52 l3 -9 M65 53 l1 -9 M76 48 l-6 -8 M85 39 l-7 -7 M95 30 l-5 -8 M106 24 l-1 -9 M117 23 l2 -9 M128 25 l5 -8 M139 29 l7 -5 M19 45 l-3 10 M31 45 l-3 10 M43 53 l-2 10 M55 60 l1 9 M68 59 l4 8 M81 51 l7 7 M94 40 l7 7 M106 34 l5 9 M120 33 l1 9 M133 35 l-1 8"/></g>
  <circle cx="143" cy="30" r="1.7" fill="#5b4036"/>
</g>
<g id="amphipod" stroke-linecap="round" stroke-linejoin="round">
  <path d="M18 45 Q11 17 44 9 Q90 -3 105 27 Q118 51 84 73 L75 62 Q95 47 84 36 Q66 20 44 32 L32 49Z" fill="#cbb38a" stroke="#806a50" stroke-width="2"/>
  <g fill="none" stroke="#9b805b" stroke-width="1.8"><path d="M36 13 L45 31 M49 8 L55 28 M63 8 L65 27 M77 10 L75 30 M90 16 L82 34 M100 25 L87 41 M103 38 L88 46 M99 51 L83 53 M93 61 L78 61"/><path d="M39 32 l-2 16 -12 11 M49 31 l1 19 -12 16 M61 30 l4 17 -8 19 M74 32 l7 17 -5 16 M81 72 l-10 7 M86 72 l5 7"/><path d="M19 30 Q1 21 3 4 M20 34 Q4 34 0 23"/></g>
  <circle cx="25" cy="27" r="3.5" fill="#34454b"/>
</g>
<g id="dish" stroke-linejoin="round" stroke-linecap="round">
 <ellipse cx="68" cy="52" rx="65" ry="38" fill="#f5f8f6" stroke="#72958d" stroke-width="2.5"/><ellipse cx="68" cy="51" rx="53" ry="27" fill="#deece8" stroke="#a0c1b6" stroke-width="1.5"/>
 <use xlink:href="#shell" x="12" y="10" transform="translate(12 18) scale(.43) translate(-12 -10)"/><use xlink:href="#amphipod" transform="translate(60 25) scale(.43)"/><use xlink:href="#worm" transform="translate(37 45) scale(.36)"/>
</g>
<g id="waves" fill="none" stroke="#82b8c2" stroke-width="2.2" stroke-linecap="round"><path d="M0 10 Q22 -2 44 10 T88 10 T132 10 T176 10 T220 10 T264 10 T308 10 T352 10 T396 10 M0 25 Q22 13 44 25 T88 25 T132 25 T176 25 T220 25 T264 25 T308 25 T352 25 T396 25"/></g>
<g id="db" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><ellipse cx="20" cy="9" rx="16" ry="6"/><path d="M4 9 V31 C4 40 36 40 36 31 V9 M4 20 C4 29 36 29 36 20"/></g>
<g id="code" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="3" width="37" height="32" rx="4"/><path d="M2 12 H39 M15 18 L9 23 L15 28 M25 18 L31 23 L25 28 M23 17 L18 29"/></g>
<g id="chart" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M5 4 V35 H39 M12 30 V21 H18 V30 M23 30 V12 H29 V30 M34 30 V6 H40 V30"/></g>
<g id="doc" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M8 3 H25 L35 13 V37 H8 Z M25 3 V13 H35 M14 20 H29 M14 26 H29 M14 32 H24"/></g>
<g id="lock" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><rect x="8" y="17" width="25" height="20" rx="3"/><path d="M13 17 V11 A7.5 7.5 0 0 1 28 11 V17 M20 25 V30"/></g>
<g id="check" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><circle cx="20" cy="20" r="16"/><path d="M11 20 L17 26 L30 13"/></g>
<g id="archive" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><rect x="5" y="4" width="31" height="9" rx="2"/><path d="M8 13 V35 H33 V13 M16 20 H25"/></g>
)---"
  render_scene <- function(scene, name, height = 970L) {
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
        I = sprintf('<use xlink:href="#%s" transform="translate(%s %s) scale(%s)" color="%s"/>',
                    z[2], z[3], z[4], z[5], z[6]),
        stop("Unknown scene record: ", z[1L])
      )
    }, character(1))
    svg <- c(sprintf('<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Arial, Liberation Sans, sans-serif">', width, height, width, height),
      '<defs><marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="4" markerHeight="4" orient="auto-start-reverse"><path d="M 0 0 L 10 5 L 0 10 Z" fill="#173646"/></marker>', illustrations, '</defs>',
      elements, '</svg>')
    stem <- file.path(out_dir, name)
    svg_file <- paste0(stem, ".svg")
    writeLines(enc2utf8(svg), svg_file, useBytes = TRUE)
    rsvg::rsvg_png(svg_file, file = paste0(stem, ".png"), width = 2400)
    rsvg::rsvg_pdf(svg_file, file = paste0(stem, ".pdf"))
    message("Created SVG, PNG and PDF: ", stem)
  }

  scientific <- r"(
R|0|0|1600|1070|0|#FFFFFF|none
R|48|33|8|66|4|#126D75|none
T|70|62|39|#173646|700|start|CHOPIN / Scientific framework
T|70|96|23|#4B626E|400|start|Field-based biomagnification factors in juvenile common sole (Solea solea) — Seine estuary, France
R|48|114|1504|36|8|#E7F1F3|none
T|800|139|20|#173646|700|middle|PCBs and HBCDD: lipid-weight basis   /   PFAS: dry-weight basis
R|48|172|470|243|14|#EEF5FA|#C6D9DB
R|48|172|7|243|3|#286487|none
T|70|207|25|#286487|700|start|Juvenile sole chemistry
T|70|348|21|#263F49|400|start|Contaminant concentrations
T|70|377|21|#263F49|400|start|Whole-body biological pools
R|565|172|470|243|14|#F1F8F8|#C6D9DB
R|565|172|7|243|3|#126D75|none
T|587|207|25|#126D75|700|start|Benthic prey chemistry
T|587|348|21|#263F49|400|start|Contaminant concentrations
T|587|377|21|#263F49|400|start|Chemically characterised prey species
R|1082|172|470|243|14|#F0F6F1|#C6D9DB
R|1082|172|7|243|3|#39735B|none
T|1104|207|25|#39735B|700|start|Diet observations
T|1104|348|20|#263F49|400|start|Stomach contents + reference prey masses
T|1104|377|20|#263F49|400|start|Btrait and Gogina et al.
R|67|223|432|103|12|#DCECF0|none
I|waves|83|230|1|#82B8C2
R|67|306|432|20|5|#DBCCB0|none
I|sole|202|229|0.94|#173646
R|584|223|432|103|12|#E4F0EC|none
R|584|306|432|20|5|#DBCCB0|none
I|worm|600|249|0.95|#173646
I|shell|762|244|0.95|#173646
I|amphipod|875|239|1|#173646
R|1101|223|432|103|12|#E5EFE7|none
I|dish|1164|232|1.05|#173646
I|chart|1378|246|1.45|#39735B
P|M 1323 274 H 1362|#39735B|2.4|yes
P|M 283 415 V 442|#126D75|3|yes
P|M 800 415 V 442|#126D75|3|yes
P|M 1317 415 V 442|#126D75|3|yes
R|48|450|470|142|14|#EEF5FA|#C6D9DB
R|48|450|7|142|3|#286487|none
T|70|485|25|#286487|700|start|Predator concentration
T|70|518|21|#263F49|400|start|C_sole: mean by compound
T|70|547|21|#263F49|400|start|Censoring scenarios where applicable
R|565|450|470|142|14|#F1F8F8|#C6D9DB
R|565|450|7|142|3|#126D75|none
T|587|485|25|#126D75|700|start|Prey concentration
T|587|518|21|#263F49|400|start|Species means, then equal-species
T|587|547|21|#263F49|400|start|mean within each phylum
R|1082|450|470|142|14|#F0F6F1|#C6D9DB
R|1082|450|7|142|3|#39735B|none
T|1104|485|25|#39735B|700|start|Diet weights
T|1104|518|20|#263F49|400|start|Phylum-level proportions
T|1104|547|20|#263F49|400|start|Equal, numerical and biomass weighting
P|M 800 592 V 626|#126D75|3|yes
P|M 1317 592 V 626|#126D75|3|yes
R|565|634|987|120|14|#E5F2F1|#A6C8C5
T|589|670|27|#126D75|700|start|Operational dietary denominator
T|589|708|23|#173646|700|start|C_diet = weighted mean of phylum concentrations
T|589|736|20|#4B626E|400|start|Weights renormalised over phyla with available finite concentrations.
P|M 283 592 V 788|#126D75|3|yes
P|M 1058 754 V 788|#126D75|3|yes
R|48|796|1504|115|14|#FFF4E4|#D9BC91
T|72|835|32|#9C5C20|700|start|Operational BMF = C_sole / C_diet
T|72|872|22|#263F49|400|start|Compound-specific, concentration-normalised ratio; not a direct measure of uptake or transfer efficiency.
R|48|929|1504|88|14|#F0EDF7|#D3CCE3
T|72|960|24|#67578D|700|start|Methodological sensitivity
T|72|990|19|#263F49|400|start|Censoring & distribution  ·  Zero-safe contrasts  ·  Prey-mass quantiles  ·  Leave-one-prey-out  ·  Seasonal prey chemistry  ·  HBCDD bounds
T|48|1047|17|#4B626E|400|start|Conceptual illustration of the analytical method — no measured values or inferred causal pathways shown.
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
I|db|314|208|0.86|#FFFFFF
R|400|198|464|560|14|#EEF7F6|#CBD7DD
R|400|198|464|54|12|#126D75|none
T|416|233|24|#FFFFFF|700|start|02  Analytical pipeline
I|code|810|208|0.86|#FFFFFF
R|896|198|320|560|14|#F1EFF7|#CBD7DD
R|896|198|320|54|12|#67578D|none
T|912|233|24|#FFFFFF|700|start|03  Outputs
I|chart|1162|207|0.86|#FFFFFF
R|1248|198|304|560|14|#FFF5E9|#CBD7DD
R|1248|198|304|54|12|#9C5C20|none
T|1264|233|24|#FFFFFF|700|start|04  Reporting
I|doc|1498|208|0.86|#FFFFFF
P|M 371 470 H 394|#173646|3|yes
P|M 867 470 H 890|#173646|3|yes
P|M 1219 470 H 1242|#173646|3|yes
R|62|270|292|116|10|#FFFFFF|#D4DEE2
T|76|298|22|#286487|700|start|chopin.data
T|76|324|19|#263F49|400|start|Chemistry, stomach contents
T|76|349|19|#263F49|400|start|and sample metadata
I|db|304|276|0.85|#286487
R|62|400|292|116|10|#FFFFFF|#D4DEE2
T|76|428|22|#286487|700|start|Prey-mass references
T|76|454|19|#263F49|400|start|Btrait (pinned commit)
T|76|479|19|#263F49|400|start|Gogina workbook (SHA-256)
R|62|530|292|104|10|#FFFFFF|#D4DEE2
T|76|558|22|#286487|700|start|Configuration
T|76|584|19|#263F49|400|start|Pinned dependencies
T|76|609|19|#263F49|400|start|Analysis settings
I|lock|304|536|0.85|#286487
R|414|270|436|86|10|#FFFFFF|#D4DEE2
T|428|298|22|#126D75|700|start|00  Preflight
T|428|324|19|#263F49|400|start|Environment, inputs and dependency checks
I|check|801|276|0.78|#126D75
R|414|366|436|132|10|#FFFFFF|#D4DEE2
T|428|394|22|#126D75|700|start|01–03  Main analyses
T|428|420|19|#263F49|400|start|Contaminant processing and censoring
T|428|445|19|#263F49|400|start|Diet reconstruction
T|428|470|19|#263F49|400|start|Operational BMF estimation
I|chart|801|372|0.78|#126D75
R|414|508|436|142|10|#FFFFFF|#D4DEE2
T|428|536|22|#126D75|700|start|03b–09  Supporting analyses
T|428|562|19|#263F49|400|start|Zero-safe and distribution comparisons
T|428|587|19|#263F49|400|start|Sample inventory, prey-mass quantiles
T|428|612|19|#263F49|400|start|Prey exclusion, season and HBCDD bounds
I|code|801|514|0.78|#126D75
R|414|660|436|84|10|#FFFFFF|#D4DEE2
T|428|688|22|#126D75|700|start|10–11  Provenance
T|428|714|19|#263F49|400|start|Post-run checks and reproducibility manifest
I|lock|801|666|0.78|#126D75
R|910|270|292|102|10|#FFFFFF|#D4DEE2
T|924|298|22|#67578D|700|start|data/
T|924|324|19|#263F49|400|start|Documented R datasets
I|db|1150|276|0.85|#67578D
R|910|384|292|103|10|#FFFFFF|#D4DEE2
T|924|412|22|#67578D|700|start|results/
T|924|438|19|#263F49|400|start|Analyses, audits and
T|924|463|19|#263F49|400|start|sensitivity results
I|chart|1150|390|0.85|#67578D
R|910|499|292|103|10|#FFFFFF|#D4DEE2
T|924|527|22|#67578D|700|start|manuscript/
T|924|553|19|#263F49|400|start|Generated figures
T|924|578|19|#263F49|400|start|and tables
I|doc|1150|505|0.85|#67578D
R|910|614|292|130|10|#FFFFFF|#D4DEE2
T|924|642|22|#67578D|700|start|results/provenance/
T|924|668|19|#263F49|400|start|Source fingerprints
T|924|693|19|#263F49|400|start|Dependency and R versions
T|924|718|19|#263F49|400|start|Git state at generation
I|lock|1150|620|0.85|#67578D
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
I|archive|1488|608|0.85|#9C5C20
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

  render_scene(scientific, "scientific_framework", height = 1070L)
  render_scene(architecture, "conceptual_workflow")
})
