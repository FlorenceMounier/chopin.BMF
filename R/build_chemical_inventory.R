#' Assemble the supplementary chemical inventory
#'
#' Current analytical decisions define the scope. Cross-check all identifiers against chopin.data metadata.
#' Descriptive names and CAS labels are a publication lookup, not a source of analytical decisions.
#' Require one-to-one keys and complete coverage; missing metadata must stop before manuscript rendering.
#' @noRd
build_chemical_inventory <- function(labels, decisions, metadata) {
  require_columns(labels, c("Family", "Group", "Acronym", "Common_name",
                            "CAS", "compound_name"), "chemical labels")
  require_columns(decisions, c("family", "compound_name", "excluded"), "chemical decisions")
  require_columns(metadata, c("chemical", "family"), "canonical chemical metadata")
  assert_key(labels, c("Family", "compound_name"), "chemical labels")
  assert_key(decisions, c("family", "compound_name"), "chemical decisions")
  assert_key(metadata, c("family", "chemical"), "canonical chemical metadata")
  if (!is.logical(decisions$excluded) || anyNA(decisions$excluded))
    stop("Missing or nonlogical chemical exclusion decisions")

  label_key <- paste(labels$Family, labels$compound_name, sep = "/")
  decision_key <- paste(decisions$family, decisions$compound_name, sep = "/")
  canonical_key <- paste(metadata$family, metadata$chemical, sep = "/")
  if (!setequal(decision_key, label_key)) {
    stop("Chemical inventory scope mismatch. Missing labels: ",
         paste(setdiff(decision_key, label_key), collapse = ", "),
         "; labels without decisions: ",
         paste(setdiff(label_key, decision_key), collapse = ", "))
  }
  if (!all(decision_key %in% canonical_key))
    stop("Unknown canonical compounds: ", paste(setdiff(decision_key, canonical_key), collapse = ", "))
  if (anyNA(labels[c("Acronym", "Common_name", "CAS")]) ||
      any(trimws(labels$Acronym) == "" | trimws(labels$Common_name) == "" |
          trimws(labels$CAS) == ""))
    stop("Missing descriptive chemical labels")
  # Validate the numeric CAS registry number (optional isomer note follows it).
  # A valid check digit does not establish chemical identity; the lookup still
  # requires a publication-level nomenclature review.
  cas <- vapply(strsplit(labels$CAS, " ", fixed = TRUE), "[", character(1), 1L)
  if (any(!grepl("^[0-9]{2,7}-[0-9]{2}-[0-9]$", cas)))
    stop("Invalid CAS number format")
  valid_cas <- vapply(cas, function(x) {
    digits <- as.integer(strsplit(gsub("-", "", x, fixed = TRUE), "", fixed = TRUE)[[1]])
    check <- sum(rev(utils::head(digits, -1L)) * seq_len(length(digits) - 1L)) %% 10
    check == utils::tail(digits, 1L)
  }, logical(1))
  if (!all(valid_cas)) stop("Invalid CAS check digit: ", paste(cas[!valid_cas], collapse = ", "))

  labels$excluded <- decisions$excluded[match(label_key, decision_key)]
  labels$selection_status <- ifelse(labels$excluded, "excluded", "retained")
  labels$Acronym_display <- ifelse(labels$excluded, paste0("*", labels$Acronym), labels$Acronym)
  labels
}
