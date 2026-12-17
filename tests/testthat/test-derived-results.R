# Integration checks on the rebuilt package datasets, independent of results/.
test_that("reference BMF data retain the complete 32 by 4 by 3 design", {
  x <- chopin.BMF::bmf_compare
  key <- c("family", "compound_name", "unit", "scenario", "diet_method")
  expect_equal(nrow(x), 384L)
  expect_equal(anyDuplicated(x[key]), 0L)
  expect_setequal(x$scenario, c("zero", "loq_half", "loq", "mle"))
  expect_setequal(x$diet_method, c("equal", "numeric", "biomass"))
  expect_true(all(is.finite(x$bmf) & x$bmf >= 0))
  expect_equal(x$bmf, x$c_sole / x$c_diet, tolerance = 1e-10)
  expect_true(all(x$unit[x$family == "PFAS"] == "ng_gdw"))
  expect_true(all(x$unit[x$family != "PFAS"] == "ng_glw"))

  ref <- x[x$scenario == "mle" & x$diet_method == "biomass", ]
  expect_equal(nrow(ref), 32L)
  expect_equal(sum(ref$bmf[ref$family == "PCB"] > 1), 1L)
  expect_equal(sum(ref$bmf[ref$family == "PFAS"] > 1), 5L)
  expect_equal(sum(ref$bmf[ref$family == "HBCDD"] > 1), 0L)
})

test_that("dataset-level diet and fit contracts are retained", {
  w <- chopin.BMF::prop_diet
  expect_equal(sum(w$p_numeric_phylum), 1, tolerance = 1e-8)
  expect_equal(sum(w$p_biomass_phylum), 1, tolerance = 1e-8)
  expect_true(all(w$p_numeric_phylum >= 0 & w$p_biomass_phylum >= 0))
  fit <- chopin.BMF::fit_audit
  expect_equal(nrow(fit), 480L)
  expect_true(all(fit$distribution == "gamma"))
  expect_equal(sum(fit$fit_status == "fitted"), 36L)
  expect_equal(sum(fit$fit_status == "insufficient_data"), 43L)
  expect_equal(sum(fit$fit_status == "not_needed"), 401L)
  expect_true(all(is.na(fit$AIC[fit$fit_status != "fitted"])))
})
