
# Run from the chopin.BMF project root

dir.create("results/provenance",
           recursive = TRUE,
           showWarnings = FALSE)

# Git version

git_output <- function(args) {
  tryCatch(
    suppressWarnings(
      system2("git", args = args, stdout = TRUE, stderr = TRUE)
    ),
    error = function(e) character(0)
  )
}
git_status_before <- git_output(c("status", "--porcelain",
                                  "--untracked-files=normal"))


# R version and installed package versions
writeLines(
  sub("[ \t]+$", "", capture.output(sessionInfo())),
  "results/provenance/sessionInfo.txt"
)

# Exact source file fingerprints
files_to_hash <- sort(unique(c(
  ".Rbuildignore", ".gitignore", ".gitattributes",
  "DESCRIPTION", "NAMESPACE", "NEWS.md",
  "CITATION.cff", "inst/CITATION", "LICENSE",
  "MIGRATION_NOTES.md", "FINAL_REVIEW.md",
  "CODE_ORGANISATION.md",
  "README.Rmd", "README.md",
  "data-raw/source_checksums.csv",
  "data-raw/chopin_data_source_checksums.csv",
  list.files("tests", pattern = "\\.R$", recursive = TRUE, full.names = TRUE),
  "inst/extdata/Gogina_data-2021-0002-01.xlsx",
  "inst/extdata/fit_audit_dictionary.csv",
  "inst/extdata/chemical_inventory_labels.csv",
  list.files("data-raw", pattern = "\\.R$", full.names = TRUE),
  list.files("R", pattern = "\\.R$", full.names = TRUE),
  "dev/01_CHOPIN_conceptual_diagrams.R",
  "man/figures/conceptual_workflow.svg",
  "man/figures/scientific_framework.svg",
  "man/figures/conceptual_workflow.png",
  "man/figures/scientific_framework.png",
  "man/figures/conceptual_workflow_AI.png",
  "man/figures/scientific_framework_AI.png",
  "manuscript/Article.Rmd", "manuscript/Article_SI.Rmd",
  "manuscript/SI_crossrefs.R", "manuscript/references.bib",
  "manuscript/elsevier-harvard.csl",
  "manuscript/assets/map_seine_publication.png",
  "manuscript/author-info-blocks.lua",
  "manuscript/scholarly-metadata.lua",
  "manuscript/template.docx", "manuscript/template_SI.docx"
)))


stopifnot(all(file.exists(files_to_hash)))

hashes <- tibble::tibble(
  file = files_to_hash,
  sha256 = vapply(
    files_to_hash,
    function(path) {
      digest::digest(object = path, algo = "sha256", file = TRUE)
    },
    character(1)
  )
)

readr::write_csv(
  hashes,
  "results/provenance/source_hashes.csv"
)

# Installed source-data package metadata
source_package <- packageDescription("chopin.data")

source_package_info <- data.frame(
  field = c("Version", "RemoteSha", "RemoteRef"),
  value = vapply(
    c("Version", "RemoteSha", "RemoteRef"),
    function(x) {
      value <- source_package[[x]]
      if (is.null(value)) NA_character_ else value
    },
    character(1)
  )
)

readr::write_csv(
  source_package_info,
  "results/provenance/chopin_data_version.csv"
)


# ============================================================
# Git provenance: record current commit and working tree status
# ============================================================



# Check that we are inside a Git repository
git_root <- git_output(c("rev-parse", "--show-toplevel"))

if (length(git_root) == 1L &&
    is.null(attr(git_root, "status"))) {

  # Current commit SHA
  git_commit <- git_output(c("rev-parse", "HEAD"))

  # Current branch
  git_branch <- git_output(c("branch", "--show-current"))

  # Check whether tracked or untracked files have changed
  git_status <- git_status_before

  git_dirty <- length(git_status) > 0L

  git_info <- tibble::tibble(
    git_commit = git_commit[1],
    git_branch = if (length(git_branch)) git_branch[1] else NA_character_,
    git_dirty = git_dirty,
    generated_at = format(
      Sys.time(), "%Y-%m-%d %H:%M:%S %z"
    )
  )

  readr::write_csv(
    git_info,
    "results/provenance/git_provenance.csv"
  )

  message("Git commit: ", git_commit[1])

  if (git_dirty) {
    warning(
      "Git working tree contains uncommitted or untracked files. ",
      "The commit SHA alone does not fully identify the analysis code."
    )
  }

} else {
  readr::write_csv(tibble::tibble(
    git_commit = NA_character_, git_branch = NA_character_,
    git_dirty = NA, generated_at = format(Sys.time(), "%Y-%m-%d %H:%M:%S %z")
  ), "results/provenance/git_provenance.csv")
  message("No Git repository detected; local Git provenance unavailable.")
}

# Generated output fingerprints, separate from source fingerprints.
outfiles <- sort(unique(c(list.files("data", full.names = TRUE, recursive = TRUE),
                          list.files("results", full.names = TRUE, recursive = TRUE),
                          list.files("manuscript/figures", full.names = TRUE, recursive = TRUE),
                          list.files("manuscript/tables", full.names = TRUE, recursive = TRUE))))
outfiles <- outfiles[!grepl("results/provenance/output_hashes.csv$|results/BUILD_COMPLETE$", outfiles)]
outfiles <- outfiles[!file.info(outfiles)$isdir]
readr::write_csv(tibble::tibble(file = outfiles, sha256 = vapply(
  outfiles, function(path) digest::digest(path, algo = "sha256", file = TRUE), character(1))),
  "results/provenance/output_hashes.csv")
