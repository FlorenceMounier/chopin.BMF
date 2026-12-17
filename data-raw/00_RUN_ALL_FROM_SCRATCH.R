# CHOPIN | Regenerate all package data and manuscript results from a clean checkout.
# Run at the root of chopin.BMF. No derived data/ or results/ are prerequisites.
# Requires the source datasets in installed {chopin.data} and the Gogina XLSX.

if (!file.exists("DESCRIPTION") ||
    !any(readLines("DESCRIPTION") == "Package: chopin.BMF")) {
  stop("Run this script from the chopin.BMF package root")
}

steps <- c(
  "00_CHOPIN_preflight.R",
  "01_CHOPIN_contamination_gamma.R",
  "02_CHOPIN_diet.R",
  "03_CHOPIN_BMF_gamma.R",
  "03b_CHOPIN_zero_safe_sensitivity.R",
  "04_CHOPIN_gamma_vs_lognormal.R",
  "05_CHOPIN_sample_inventory_supplementary.R",
  "06_CHOPIN_BMF_mass_quantiles.R",
  "07_CHOPIN_leave_one_prey_out.R",
  "08_CHOPIN_prey_season_sensitivity.R",
  "09_CHOPIN_HBCDD_isomer_bounds.R",
  "13_CHOPIN_cross_sensitivity.R",
  "14_CHOPIN_graphical_abstract.R"
)

run_all <- function() {
  source("data-raw/00_CHOPIN_config.R", local = TRUE)
  if (!isTRUE(SAVE_TO_PACKAGE)) stop("Full rebuild requires SAVE_TO_PACKAGE = TRUE")
  # Never mingle a prior or partially generated result with a fresh run.
  roots <- c("data", "results", "manuscript/figures", "manuscript/tables")
  populated <- roots[vapply(roots, function(d) dir.exists(d) &&
    length(list.files(d, all.files = TRUE, no.. = TRUE)) > 0L, logical(1))]
  old_reports <- c("manuscript/Article.docx", "manuscript/Article_SI.docx", "README.html")
  old_reports <- old_reports[file.exists(old_reports)]
  if (length(populated) || length(old_reports)) {
    backup <- file.path("archive", "runs", format(Sys.time(), "%Y%m%d_%H%M%S"))
    if (dir.exists(backup)) stop("Backup already exists; retry after checking archive")
    for (d in c(populated, old_reports)) {
      dest <- file.path(backup, d)
      dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
      if (!file.rename(d, dest)) stop("Could not archive previous output: ", d)
    }
  }
  for (d in roots) dir.create(d, recursive = TRUE, showWarnings = FALSE)
  for (step in steps) {
    path <- file.path("data-raw", step)
    if (!file.exists(path)) stop("Missing pipeline script: ", path)
    message("\n>>> Running ", step)
    # Independent environments prevent accidental reliance on stale R objects.
    source(path, local = new.env(parent = globalenv()), echo = FALSE)
    message("<<< Finished ", step)
  }
  message("\n>>> Post-run source/results consistency check")
  source("data-raw/10_CHOPIN_postrun_provenance.R",
         local = new.env(parent = globalenv()), echo = FALSE)

  message("<<< Consistency check passed")
  source("data-raw/12_CHOPIN_isotope_inventory.R", local = new.env(parent = globalenv()))

# Reproducibility manifest
  message("\n>>> Generating reproducibility manifest")
  source(
    "data-raw/11_CHOPIN_reproductibility_manifest.R",
    local = new.env(parent = globalenv()),
    echo = FALSE
  )
  message("<<< Reproducibility manifest generated")
  writeLines(c("status=complete", paste0("version=", read.dcf("DESCRIPTION", "Version")[1,1]),
               paste0("completed_at=", format(Sys.time(), "%Y-%m-%d %H:%M:%S %z"))),
             "results/BUILD_COMPLETE")
  message("Rebuild completed; scientific review and R CMD check are still required.")
}

run_all()
