# Canonical long-table keys; sample tags alone are not globally unique.
sample_keys <- c("matrix", "sample_TAG", "sample_type")
chemical_keys <- c(sample_keys, "compound")

#' Validate required columns
#'
#' Fail early with a human-readable source label.
#' @noRd
require_columns <- function(x, cols, label) {
  miss <- setdiff(cols, names(x))
  if (length(miss)) stop(label, ": missing columns: ", paste(miss, collapse = ", "))
  invisible(TRUE)
}

#' Validate a canonical data key
#'
#' Require all key columns and reject missing or duplicated combinations.
#' @noRd
assert_key <- function(x, keys, label) {
  require_columns(x, keys, label)
  if (anyNA(x[keys]) || anyDuplicated(x[keys])) stop(label, ": missing or duplicated key")
  invisible(TRUE)
}
