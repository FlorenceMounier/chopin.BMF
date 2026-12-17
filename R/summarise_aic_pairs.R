#' Summarise paired AIC comparisons
#'
#' Each row compares gamma and lognormal fitted on the same group, observations, LOQs and unit.
#' Only finite paired AICs from successful fits are comparable. The threshold is descriptive, not a hypothesis test.
#' A negative gamma-minus-lognormal delta favours gamma. AIC does not select the reference estimator.
#' @noRd
summarise_aic_pairs <- function(pairs) {
  require_columns(pairs, c("fit_status_gamma", "fit_status_lognormal",
                           "delta_AIC_gamma_minus_lognormal"), "paired AIC")
  d <- pairs$delta_AIC_gamma_minus_lognormal
  comparable <- pairs$fit_status_gamma %in% "fitted" &
    pairs$fit_status_lognormal %in% "fitted"
  if (any(comparable != is.finite(d)))
    stop("AIC delta must be finite exactly for successfully paired fits")
  d <- d[comparable]
  tibble::tibble(
    n_pairs = nrow(pairs),
    n_comparisons = length(d),
    n_gamma_better = sum(d < 0),
    n_lognormal_better = sum(d > 0),
    n_equal = sum(d == 0),
    n_delta_below_2 = sum(abs(d) < 2),
    n_gamma_advantage_ge_2 = sum(d <= -2),
    n_lognormal_advantage_ge_2 = sum(d >= 2),
    median_delta = if (length(d)) stats::median(d) else NA_real_,
    min_delta = if (length(d)) min(d) else NA_real_,
    max_delta = if (length(d)) max(d) else NA_real_
  )
}
