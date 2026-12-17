#' Finite arithmetic mean
#'
#' Return NA_real_ when no finite values remain.
#' @noRd
safe_mean <- function(x) {
  x <- x[is.finite(x)]
  if (!length(x)) NA_real_ else mean(x)
}

#' Safe predator-to-prey ratio
#'
#' A finite zero numerator is valid; a nonpositive or nonfinite denominator is undefined.
#' @noRd
safe_ratio <- function(num, den) {
  if_else(is.finite(num) & is.finite(den) & den > 0,
          num / den, NA_real_)
}

#' Weighted mean over represented diet groups
#'
#' Renormalise nonnegative weights over represented groups only. Reject invalid or missing values; do not silently treat them as zero.
#' @noRd
weighted_diet_mean <- function(values, weights) {
  if (!length(values) || length(values) != length(weights) ||
      any(!is.finite(values)) || any(!is.finite(weights)) ||
      any(values < 0) || any(weights < 0) || sum(weights) <= 0) return(NA_real_)
  sum(values * weights) / sum(weights)
}

#' Validate unique grouping keys
#'
#' Stop on repeated key combinations before analytical joins.
#' @noRd
check_unique <- function(data, by) {
  duplicates <- data |> count(across(all_of(by))) |> filter(n > 1)
  if (nrow(duplicates)) stop("Duplicate keys: ", paste(by, collapse = ", "))
  invisible(TRUE)
}
