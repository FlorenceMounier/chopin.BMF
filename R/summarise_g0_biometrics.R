#' Summarise individuals contributing to the selected pools
#'
#' Match sample tag and season, then validate individual identifiers.
#' Report medians and empirical 16th/84th percentiles; these are not confidence intervals or independent chemical replicates.
#' @noRd
summarise_g0_biometrics <- function(soles, biometrics, season = "autumn") {
  require_columns(soles, c("sample_TAG", "season", "class", "sample_type"), "sole metadata")
  require_columns(biometrics, c("sample_TAG", "fish_TAG", "season", "length_TL_cm",
                                  "mass_tot_gww"), "individual biometrics")
  pools <- soles[soles$class == "G0" & soles$season == season &
                   soles$sample_type == "pool", c("sample_TAG", "season")]
  assert_key(pools, c("sample_TAG", "season"), "selected pools")
  individuals <- semi_join(biometrics, pools, by = c("sample_TAG", "season"))
  assert_key(individuals, c("fish_TAG"), "selected individual biometrics")
  if (!nrow(individuals) || nrow(anti_join(pools, individuals,
      by = c("sample_TAG", "season")))) stop("Missing selected pool biometrics")
  lengths <- individuals$length_TL_cm
  mass <- individuals$mass_tot_gww
  lengths <- lengths[is.finite(lengths) & lengths > 0]
  mass <- mass[is.finite(mass) & mass > 0]
  if (!length(lengths) || !length(mass)) stop("No positive individual biometrics")
  tibble::tibble(n_pools = nrow(pools), n_individuals = nrow(individuals),
                 n_length = length(lengths), n_mass = length(mass),
                 median_length = stats::median(lengths),
                 length_q16 = unname(stats::quantile(lengths, .16)),
                 length_q84 = unname(stats::quantile(lengths, .84)),
                 median_ww = stats::median(mass),
                 ww_q16 = unname(stats::quantile(mass, .16)),
                 ww_q84 = unname(stats::quantile(mass, .84)))
}
