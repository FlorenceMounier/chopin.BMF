# CHOPIN M10 — dynamic SI references in the main manuscript.
# IMPORTANT: Word REF fields are scoped to one .docx; a link from Article.docx
# to a separately knitted Article_SI.docx cannot be a native officedown REF.
# Instead the main manuscript prints SI identifiers regenerated from the
# actual, ordered SI Rmd figure/table caption chunks every time it knits.
# Keep Article_SI.Rmd and this helper together in the manuscript/ directory.

.si_index <- local({
  path <- "Article_SI.Rmd"
  if (!file.exists(path)) {
    stop("Cannot find Article_SI.Rmd, knit Article_SI.Rmd before knitting Article.Rmd.")
  }
  lines <- readLines(path, encoding = "UTF-8", warn = FALSE)
  headers <- grep("^```\\{r[[:space:]]+", lines, value = TRUE)
  types <- character()
  ids <- character()

  for (h in headers) {
    if (grepl("tab\\.cap[[:space:]]*=", h)) {
      hit <- regmatches(h, regexec('tab\\.id[[:space:]]*=[[:space:]]*"([^"]+)"', h))[[1]]
      if (length(hit) < 2L) stop("Missing tab.id for SI caption: ", substr(h, 1, 130))
      types <- c(types, "tab")
      ids <- c(ids, hit[2])
    } else if (grepl("fig\\.cap[[:space:]]*=", h)) {
      hit <- regmatches(h, regexec("^```\\{r[[:space:]]+([A-Za-z][A-Za-z0-9_-]*)", h))[[1]]
      if (length(hit) < 2L) stop("Missing figure chunk label: ", substr(h, 1, 130))
      if (identical(hit[2], "fig-bmf-mass-crossings") &&
          !file.exists("figures/Fig.S_mass_quantile_threshold_sensitive.png")) {
        stop("Missing mandatory SI figure Fig.S_mass_quantile_threshold_sensitive.png")
      }
      types <- c(types, "fig")
      ids <- c(ids, hit[2])
    }
  }
  if (anyDuplicated(paste(types, ids))) stop("Duplicated SI caption identifiers.")
  data.frame(type = types, id = ids,
             number = ave(seq_along(ids), types, FUN = seq_along),
             stringsAsFactors = FALSE)
})

si_ref <- function(id, type = c("fig", "tab")) {
  type <- match.arg(type)
  matched <- .si_index[.si_index$id == id & .si_index$type == type, , drop = FALSE]
  if (nrow(matched) != 1L) {
    stop("Missing SI ", type, " reference: ", id,
         ". Check the SI Rmd label and whether its figure has been generated.")
  }
  paste0(if (type == "fig") "Supplementary Fig. S" else "Supplementary Table S",
         matched$number)
}
