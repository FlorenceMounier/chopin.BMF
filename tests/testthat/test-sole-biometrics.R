test_that("selected individual biometrics are distinct from pooled chemistry", {
  x <- chopin.BMF:::summarise_g0_biometrics(chopin.data::soles_samples,
      chopin.data::soles_G0_pools_biometrics)
  expect_equal(x$n_pools, 10)
  expect_equal(x$n_individuals, 98)
  expect_equal(x$median_length, 10.5)
  expect_equal(x$median_ww, 8.9159)
  expect_true(x$length_q16 <= x$median_length && x$median_length <= x$length_q84)
})

