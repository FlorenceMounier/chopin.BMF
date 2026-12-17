test_that("AIC summary compares only successful paired fits and treats ties explicitly", {
  pairs <- tibble::tibble(
    fit_status_gamma = c(rep("fitted", 5), "not_needed", "insufficient_data"),
    fit_status_lognormal = c(rep("fitted", 5), "not_needed", "fitted"),
    delta_AIC_gamma_minus_lognormal = c(-2, -0.5, 0, 0.2, 2, NA_real_, NA_real_)
  )
  a <- chopin.BMF:::summarise_aic_pairs(pairs)
  expect_equal(a$n_pairs, 7L)
  expect_equal(a$n_comparisons, 5L)
  expect_equal(c(a$n_gamma_better, a$n_lognormal_better, a$n_equal), c(2L, 2L, 1L))
  expect_equal(a$n_delta_below_2, 3L)
  expect_equal(c(a$n_gamma_advantage_ge_2, a$n_lognormal_advantage_ge_2), c(1L, 1L))
  expect_equal(a$median_delta, 0)
  expect_true(is.na(chopin.BMF:::summarise_aic_pairs(pairs[6:7, ])$median_delta))
  pairs$delta_AIC_gamma_minus_lognormal[6] <- 1
  expect_error(chopin.BMF:::summarise_aic_pairs(pairs), "finite exactly")
})
