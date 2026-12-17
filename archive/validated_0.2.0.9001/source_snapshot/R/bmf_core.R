#' @import dplyr tidyr
#' @importFrom stringr str_remove
#' @importFrom stats dgamma dlnorm median optim pgamma plnorm pnorm sd var
NULL

# Internal analytical engine. Sourced by the rebuild scripts and tested as package code.
# The historical estimand and group definitions are deliberately preserved.

safe_mean <- function(x) {
  x <- x[is.finite(x)]
  if (!length(x)) NA_real_ else mean(x)
}

safe_ratio <- function(num, den) {
  if_else(is.finite(num) & is.finite(den) & den > 0,
          num / den, NA_real_)
}

weighted_diet_mean <- function(values, weights) {
  if (!length(values) || length(values) != length(weights) ||
      any(!is.finite(values)) || any(!is.finite(weights)) ||
      any(values < 0) || any(weights < 0) || sum(weights) <= 0) return(NA_real_)
  sum(values * weights) / sum(weights)
}

check_unique <- function(data, by) {
  duplicates <- data |> count(across(all_of(by))) |> filter(n > 1)
  if (nrow(duplicates)) stop("Duplicate keys: ", paste(by, collapse = ", "))
  invisible(TRUE)
}

calc_bmfs <- function(sole_data, prey_data, diet_data) {
  keys <- c("scenario", "family", "compound_name", "unit")
  check_unique(diet_data, "Phylum")
  stopifnot(all(is.finite(diet_data$p_numeric)), all(is.finite(diet_data$p_biomass)),
            all(diet_data$p_numeric >= 0), all(diet_data$p_biomass >= 0))

  sole_mean <- sole_data |>
    group_by(across(all_of(keys))) |>
    summarise(c_sole = safe_mean(value),
              n_sole = sum(is.finite(value)), .groups = "drop")

  prey_mean <- prey_data |>
    group_by(across(all_of(keys)), species, Phylum) |>
    summarise(c_prey = safe_mean(value),
              n_prey_samples = sum(is.finite(value)), .groups = "drop")

  by_prey <- prey_mean |>
    inner_join(sole_mean, by = keys, relationship = "many-to-one") |>
    mutate(bmf_prey = safe_ratio(c_sole, c_prey))

  by_phylum <- prey_mean |>
    filter(is.finite(c_prey)) |>
    group_by(across(all_of(c(keys, "Phylum")))) |>
    summarise(c_phylum = mean(c_prey),
              n_species = n_distinct(species), .groups = "drop") |>
    inner_join(diet_data, by = "Phylum", relationship = "many-to-one")

  by_compound <- by_phylum |>
    group_by(across(all_of(keys))) |>
    summarise(
      n_phyla = n_distinct(Phylum),
      n_species = sum(n_species),
      coverage_numeric = sum(p_numeric),
      coverage_biomass = sum(p_biomass),
      c_equal = mean(c_phylum),
      c_numeric = weighted_diet_mean(c_phylum, p_numeric),
      c_biomass = weighted_diet_mean(c_phylum, p_biomass),
      .groups = "drop"
    ) |>
    inner_join(sole_mean, by = keys, relationship = "one-to-one")

  comparison <- by_compound |>
    pivot_longer(c(c_equal, c_numeric, c_biomass),
                 names_to = "diet_method", values_to = "c_diet") |>
    mutate(diet_method = str_remove(diet_method, "^c_"),
           bmf = safe_ratio(c_sole, c_diet),
           threshold_above_one = if_else(is.finite(bmf), bmf > 1, NA))
  list(prey = by_prey, phylum = by_phylum, comparison = comparison)
}

fit_censored_group <- function(df, distribution, min_n = 3L, min_uncensored = 2L) {
  stopifnot(distribution %in% c("gamma", "lognormal"), nrow(df) > 0)
  stopifnot(!anyNA(df$censored), all(is.na(df$concentration[df$censored])),
            all(is.finite(df$loq[df$censored]) & df$loq[df$censored] > 0),
            all(is.finite(df$concentration[!df$censored]) & df$concentration[!df$censored] > 0))
  cc <- which(df$censored %in% TRUE)
  uu <- which(df$censored %in% FALSE)
  n <- nrow(df)
  status <- "not_needed"
  fit_error <- NA_character_
  p1 <- p2 <- log_likelihood <- NA_real_
  value <- df$concentration
  value[cc] <- df$loq[cc] / 2

  if (length(cc)) {
    if (any(!is.finite(df$concentration[uu]) | df$concentration[uu] <= 0)) {
      status <- "failed"
      fit_error <- "Nonpositive/invalid uncensored concentrations"
    } else if (n < min_n || length(uu) < min_uncensored) {
      status <- "insufficient_data"
    } else {
      unit_scale <- median(df$concentration[uu])
      y <- df$concentration[uu] / unit_scale
      L <- df$loq[cc] / unit_scale

      starts <- if (distribution == "lognormal") {
        mu0 <- mean(log(y)); s0 <- max(sd(log(y)), 0.3)
        list(c(mu0, log(s0)), c(mu0 - 1, log(s0 + 0.5)),
             c(mu0 + 1, log(s0 + 0.5)))
      } else {
        m <- mean(y); v <- max(var(y), m^2 / 4)
        k <- max(0.1, m^2 / v)
        list(log(c(k, m / k)), log(c(1, m)), log(c(2, m / 2)))
      }

      neg_loglik <- function(par) {
        if (distribution == "lognormal") {
          a <- dlnorm(y, meanlog = par[1], sdlog = exp(par[2]), log = TRUE)
          b <- plnorm(L, meanlog = par[1], sdlog = exp(par[2]), log.p = TRUE)
        } else {
          a <- dgamma(y, shape = exp(par[1]), scale = exp(par[2]), log = TRUE)
          b <- pgamma(L, shape = exp(par[1]), scale = exp(par[2]), log.p = TRUE)
        }
        if (any(!is.finite(c(a, b)))) return(1e100)
        -sum(a) - sum(b)
      }
      trials <- lapply(starts, function(start) {
        tryCatch(suppressWarnings(optim(
          start, neg_loglik, method = "L-BFGS-B",
          lower = c(-20, -15), upper = c(20, 15),
          control = list(maxit = 2000)
        )), error = function(e) NULL)
      })
      trials <- Filter(function(x) !is.null(x) && x$convergence == 0 &&
                         is.finite(x$value) && x$value < 1e99, trials)

      if (!length(trials)) {
        status <- "failed"
        fit_error <- "Likelihood optimisation failed"
      } else {
        best <- trials[[which.min(vapply(trials, `[[`, numeric(1), "value"))]]
        par <- best$par
        if (distribution == "lognormal") {
          mu <- par[1]; sig <- exp(par[2]); z <- (log(L) - mu) / sig
          estimates <- exp(mu + sig^2 / 2 +
                             pnorm(z - sig, log.p = TRUE) -
                             pnorm(z, log.p = TRUE)) * unit_scale
          p1 <- mu + log(unit_scale)  # meanlog on original concentration axis
          p2 <- sig                    # sdlog
        } else {
          shape <- exp(par[1]); scale <- exp(par[2]) * unit_scale
          # E[X|X <= LOQ] = shape*scale*F_gamma(shape+1)/F_gamma(shape)
          estimates <- shape * scale * exp(
            pgamma(df$loq[cc], shape = shape + 1, scale = scale, log.p = TRUE) -
              pgamma(df$loq[cc], shape = shape, scale = scale, log.p = TRUE))
          p1 <- shape; p2 <- scale
        }
        if (all(is.finite(estimates) & estimates >= 0 &
                estimates <= df$loq[cc] * (1 + 1e-8))) {
          value[cc] <- estimates
          status <- "fitted"
          # Density contribution transforms with the Jacobian; CDF does not.
          log_likelihood <- -best$value - length(uu) * log(unit_scale)
        } else {
          status <- "failed"
          fit_error <- "Invalid conditional expectation"
        }
      }
    }
  }

  df$distribution <- distribution
  df$value <- value
  df$imputation_method <- if_else(
    df$censored,
    if (status == "fitted") "mle" else "loq_half_fallback",
    "observed"
  )
  audit <- df |> slice(1) |>
    transmute(across(all_of(c("family", "compound_name", "compartment", "group"))), distribution, unit, n_observations = n,
              n_censored = length(cc), n_positive_observations = length(uu),
              pct_censored = 100 * length(cc) / n,
              fit_status = status,
              fallback_method = if (status %in% c("failed", "insufficient_data"))
                "loq_half" else NA_character_,
              fit_error = fit_error,
              gamma_shape = if (status == "fitted" && distribution == "gamma") p1 else NA_real_,
              gamma_scale = if (status == "fitted" && distribution == "gamma") p2 else NA_real_,
              lognormal_meanlog = if (status == "fitted" && distribution == "lognormal") p1 else NA_real_,
              lognormal_sdlog = if (status == "fitted" && distribution == "lognormal") p2 else NA_real_,
              log_likelihood = log_likelihood,
              AIC = if (is.finite(log_likelihood)) 4 - 2 * log_likelihood else NA_real_,
              n_imputed = length(cc),
              n_imputed_mle = if (status == "fitted") length(cc) else 0L,
              n_imputed_loq_half = if (status %in% c("failed", "insufficient_data"))
                length(cc) else 0L,
              n_unresolved = sum(!is.finite(df$value)),
              imputed_concentration_min = if (length(cc)) min(value[cc]) else NA_real_,
              imputed_concentration_median = if (length(cc)) median(value[cc]) else NA_real_,
              imputed_concentration_max = if (length(cc)) max(value[cc]) else NA_real_)
  list(data = df, audit = audit)
}

if (isNamespace(environment())) utils::globalVariables(c("n", "value", "species", "Phylum", "c_prey", "c_sole",
  "c_phylum", "n_species", "p_numeric", "p_biomass", "c_equal", "c_numeric",
  "c_biomass", "c_diet", "diet_method", "bmf", "unit"))
