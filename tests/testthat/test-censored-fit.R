test_that("censoring fallback is explicit and leaves positives unchanged", {
  d <- tibble::tibble(family = "PFAS", compound_name = "test",
    compartment = "Sole", group = "Solea solea", unit = "ng_gdw",
    censored = c(FALSE, TRUE), concentration = c(2, NA_real_), loq = c(NA_real_, 4))
  for (model in c("gamma", "lognormal")) {
    r <- chopin.BMF:::fit_censored_group(d, model)
    expect_equal(r$data$value, c(2, 2))
    expect_equal(r$audit$fit_status, "insufficient_data")
    expect_equal(r$audit$n_imputed_loq_half, 1)
  }
  d$concentration[2] <- 4
  expect_error(chopin.BMF:::fit_censored_group(d, "gamma"))
})

test_that("fit diagnostics use the original concentration axis", {
  d <- tibble::tibble(family = "PFAS", compound_name = "test",
    compartment = "Sole", group = "Solea solea", unit = "ng_gdw",
    censored = c(FALSE, FALSE, FALSE, TRUE),
    concentration = c(2, 4, 8, NA_real_), loq = c(NA_real_, NA_real_, NA_real_, 1))
  for (model in c("gamma", "lognormal")) {
    a <- chopin.BMF:::fit_censored_group(d, model)$audit
    expect_equal(a$fit_status, "fitted")
    if (model == "gamma") {
      ll <- sum(stats::dgamma(c(2,4,8), shape = a$gamma_shape, scale = a$gamma_scale, log = TRUE)) +
        stats::pgamma(1, shape = a$gamma_shape, scale = a$gamma_scale, log.p = TRUE)
    } else {
      ll <- sum(stats::dlnorm(c(2,4,8), meanlog = a$lognormal_meanlog, sdlog = a$lognormal_sdlog, log = TRUE)) +
        stats::plnorm(1, meanlog = a$lognormal_meanlog, sdlog = a$lognormal_sdlog, log.p = TRUE)
    }
    expect_equal(a$log_likelihood, ll, tolerance = 1e-8)
    expect_equal(a$AIC, 4 - 2 * ll, tolerance = 1e-8)
  }
})

