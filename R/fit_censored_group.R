#' Fit a left-censored concentration distribution
#'
#' Fit gamma or lognormal within one compound and biological group using positive observations and record-specific LOQs.
#' Use LOQ/2 if fitting is not feasible or fails; leave quantified values unchanged.
#' Return record-level imputations and one audit row, including fitted parameters on the original concentration scale and AIC when available.
#' @noRd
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
