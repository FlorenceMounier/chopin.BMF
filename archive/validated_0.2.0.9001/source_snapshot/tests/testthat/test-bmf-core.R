test_that("ratios retain valid zeros and reject undefined denominators", {
  expect_equal(chopin.BMF:::safe_ratio(c(0, 1, 1, 2), c(1, 0, NA, 4)),
               c(0, NA_real_, NA_real_, .5))
})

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

test_that("same-species averaging precedes equal-species phylum means", {
  s <- tibble::tibble(scenario = "mle", family = "PFAS", compound_name = "test",
    unit = "ng_gdw", value = c(9, 11))
  p <- tibble::tibble(scenario = "mle", family = "PFAS", compound_name = "test",
    unit = "ng_gdw", species = c("A","A","B","C"),
    Phylum = c("Annelida","Annelida","Annelida","Mollusca"), value = c(1,3,6,8))
  w <- tibble::tibble(Phylum = c("Annelida","Mollusca","Cnidaria"),
    p_numeric = c(.2,.3,.5), p_biomass = c(.4,.1,.5))
  r <- chopin.BMF:::calc_bmfs(s,p,w)$comparison
  expect_equal(r$c_diet[match(c("equal","numeric","biomass"), r$diet_method)],
    c(6, (.2*4+.3*8)/.5, (.4*4+.1*8)/.5))
  expect_equal(r$coverage_numeric, rep(.5,3))
  expect_equal(r$coverage_biomass, rep(.5,3))
  expect_equal(r$bmf, 10/r$c_diet)
  expect_error(chopin.BMF:::calc_bmfs(s,p,rbind(w,w[1,])), "Duplicate")
})

test_that("diet-weighted concentrations never treat missing weights as zero", {
  expect_equal(chopin.BMF:::weighted_diet_mean(c(2, 6), c(.1,.3)), 5)
  expect_true(is.na(chopin.BMF:::weighted_diet_mean(c(2, 6), c(0,0))))
  expect_true(is.na(chopin.BMF:::weighted_diet_mean(c(2, 6), c(.1,NA))))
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
