# CHOPIN | Publication graphical abstract (Marine Pollution Bulletin)
# Run from the chopin.BMF root after 13_CHOPIN_cross_sensitivity.R.
# Reads the current analytical output; does not modify any analytical result.
# Only base/recommended R packages are used (grid and grDevices).

local({
  input <- "results/reviewer_checks/BMF_cross_sensitivity_summary.csv"
  output <- "manuscript/figures"
  if (!file.exists(input)) stop("Run the cross-sensitivity analysis first.")
  d <- utils::read.csv(input, stringsAsFactors = FALSE, check.names = FALSE)
  keys <- c("family", "compound_name", "unit")
  required <- c(keys, "n_values", "n_valid", "classification")
  stopifnot(all(required %in% names(d)), nrow(d) > 0L,
            !anyNA(d[required]), !anyDuplicated(d[keys]),
            all(d$n_valid == d$n_values))
  levels <- c("Always > 1", "Always < 1", "Method-dependent")
  if (!all(d$classification %in% levels)) {
    stop("Classification changed: review the graphical abstract before export.")
  }
  counts <- as.integer(table(factor(d$classification, levels = levels)))
  n <- nrow(d)
  stopifnot(sum(counts) == n)

  dir.create(output, recursive = TRUE, showWarnings = FALSE)
  ink <- "#19354C"
  secondary <- "#446071"
  teal <- "#147D78"
  light <- "#E9F4F2"
  blue <- "#EAF0F6"
  colors <- c("#B8553E", "#147D78", "#C69435")

  draw <- function() {
    grid::grid.newpage()
    label <- function(x, y, text, size = 14, color = ink, bold = FALSE,
                      just = "centre") {
      grid::grid.text(text, x = x, y = y, just = just,
                     gp = grid::gpar(col = color, fontsize = size,
                                      fontfamily = "sans",
                                      fontface = if (bold) "bold" else "plain",
                                      lineheight = 1.15))
    }
    panel <- function(x, y, w, h, fill) {
      grid::grid.roundrect(x = x, y = y, width = w, height = h,
                          r = grid::unit(2.5, "mm"),
                          gp = grid::gpar(fill = fill, col = NA))
    }
    arrow <- function(x1, x2) {
      grid::grid.lines(x = c(x1, x2), y = c(.49, .49),
                       arrow = grid::arrow(type = "closed",
                                           length = grid::unit(2.5, "mm")),
                       gp = grid::gpar(col = secondary, lwd = 2,
                                       fill = secondary))
    }

    label(.5, .91, "Field-based biomagnification in juvenile common sole",
          20, bold = TRUE)
    label(.5, .825, "Seine estuary, France  |  PCBs / HBCDD / PFAS", 14, secondary)

    # Inputs, assumptions and observed classification stability.
    panel(.146, .48, .252, .59, light)
    panel(.470, .48, .290, .59, blue)
    panel(.824, .48, .320, .59, "#F6F5F1")
    arrow(.279, .313)
    arrow(.623, .657)

    # Simple vector pictograms; Erlenmeyer denotes chemical analysis,
    # magnifying glass denotes examination of stomach contents.
    # Captions identify the material and sample counts reported in Article.Rmd.
    icon <- function(kind, x, y) {
      grid::pushViewport(grid::viewport(
        x = x, y = y, width = grid::unit(11, "mm"),
        height = grid::unit(10, "mm")
      ))
      on.exit(grid::popViewport())
      stroke <- grid::gpar(col = teal, lwd = 1.4, fill = NA,
                           linejoin = "round", lineend = "round")
      filled <- grid::gpar(col = teal, fill = "#B6DDD5", lwd = 1.3,
                           linejoin = "round")
      solid <- grid::gpar(col = NA, fill = ink)
      # Organism in the upper-left portion, leaving space for the analysis icon.
      grid::pushViewport(grid::viewport(x = .34, y = .59,
                                        width = .70, height = .76))
      if (kind %in% c("sole", "diet")) {
        # Schematic flatfish silhouette.
        grid::grid.polygon(
          x = c(.18, .07, .07, .18, .30, .51, .71, .90, .82,
                .63, .42, .25),
          y = c(.50, .33, .67, .57, .72, .76, .68, .51, .36,
                .28, .31, .43),
          gp = filled
        )
        grid::grid.circle(x = .76, y = .56, r = .035, gp = solid)
      } else {
        # Generic bivalve shell representing the benthic assemblage.
        grid::grid.polygon(
          x = c(.50, .13, .07, .16, .31, .50, .69, .84, .93, .87),
          y = c(.15, .41, .61, .76, .88, .92, .88, .76, .61, .41),
          gp = filled
        )
        xs <- c(.16, .31, .50, .69, .84)
        ys <- c(.76, .88, .92, .88, .76)
        for (i in seq_along(xs)) {
          grid::grid.lines(x = c(.50, xs[i]), y = c(.15, ys[i]),
                           gp = stroke)
        }
      }
      grid::popViewport()

      # Secondary symbol: conical laboratory flask or observation magnifier.
      grid::pushViewport(grid::viewport(x = .77, y = .36,
                                        width = .49, height = .66))
      if (kind %in% c("sole", "benthos")) {
        # Erlenmeyer: white glass silhouette, coloured liquid, narrow neck.
        outline_x <- c(.35, .35, .08, .08, .92, .92, .65, .65)
        outline_y <- c(.90, .59, .15, .08, .08, .15, .59, .90)
        grid::grid.polygon(x = outline_x, y = outline_y,
                           gp = grid::gpar(col = teal, fill = "white",
                                           lwd = 1.3, linejoin = "round"))
        grid::grid.polygon(x = c(.25, .75, .87, .87, .13, .13),
                           y = c(.40, .40, .15, .13, .13, .15),
                           gp = grid::gpar(col = NA, fill = "#B6DDD5"))
        grid::grid.lines(x = c(.29, .71), y = c(.91, .91), gp = stroke)
      } else {
        # Magnifying glass for visual dietary observation.
        grid::grid.circle(x = .40, y = .60, r = .27,
                           gp = grid::gpar(col = teal, fill = "white",
                                           lwd = 1.4))
        grid::grid.lines(x = c(.60, .87), y = c(.40, .13),
                         gp = stroke)
      }
      grid::popViewport()
    }

    label(.146, .717, "FIELD DATA", 14, teal, TRUE)
    rows <- c(.606, .451, .296)
    materials <- c("Sole chemistry", "Prey chemistry", "Stomach contents")
    sample_sizes <- c("10 pools (98 fish)", "50 pools (16 species)",
                      "124 individual soles")
    kinds <- c("sole", "benthos", "diet")
    for (i in seq_along(rows)) {
      icon(kinds[i], .058, rows[i])
      label(.086, rows[i] + .025, materials[i], 11.5, ink, TRUE, "left")
      label(.086, rows[i] - .030, sample_sizes[i], 11, secondary,
            FALSE, "left")
    }

    label(.470, .717, "TESTED ASSUMPTIONS", 14, ink, TRUE)
    label(.470, .604, "Dietary weighting", 15, bold = TRUE)
    label(.470, .490, "Censored data", 15, bold = TRUE)
    label(.470, .376, "Prey mass and coverage", 14, bold = TRUE)
    label(.470, .264, "Separately tested scenarios", 12, secondary)

    label(.824, .717, paste(n, "RETAINED COMPOUNDS"), 14, ink, TRUE)
    titles <- c("Always above 1", "Always below 1", "Method-dependent")
    ys <- c(.596, .474, .352)
    for (i in seq_along(counts)) {
      label(.704, ys[i], as.character(counts[i]), 24, colors[i], TRUE, "left")
      label(.760, ys[i] + .01, titles[i], 13, ink, FALSE, "left")
      # Common denominator: all retained compounds.
      grid::grid.rect(x = .760, y = ys[i] - .045,
                      width = .20, height = .013, just = "left",
                      gp = grid::gpar(fill = "#DFE3E4", col = NA))
      grid::grid.rect(x = .760, y = ys[i] - .045,
                      width = .20 * counts[i] / n, height = .013, just = "left",
                      gp = grid::gpar(fill = colors[i], col = NA))
    }
    label(.824, .228, "Threshold: BMF = 1", 12, secondary)

    # Take-home message; avoid interpreting the ratios as direct transfer.
    label(.5, .098,
          "Field concentration ratios depend on analytical and ecological choices.",
          15, ink, TRUE)
  }

  # Prefer Cairo PDF for embedded fonts. The non-Cairo PDF fallback has
  # vector geometry but its typography should be checked before submission.
  export_pdf <- function(path) {
    if (capabilities("cairo")) {
      grDevices::cairo_pdf(path, width = 9, height = 4, family = "sans")
    } else {
      grDevices::pdf(path, width = 9, height = 4, useDingbats = FALSE)
    }
    on.exit(grDevices::dev.off())
    draw()
  }
  export_png <- function(path) {
    grDevices::png(path, width = 2700, height = 1200, res = 300,
                   bg = "white")
    on.exit(grDevices::dev.off())
    draw()
  }
  export_pdf(file.path(output, "Graphical_abstract.pdf"))
  export_png(file.path(output, "Graphical_abstract.png"))
  message("Graphical abstract generated; classification counts: ",
          paste(counts, collapse = " / "))
})
