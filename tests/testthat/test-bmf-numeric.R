test_that("ratios retain valid zeros and reject undefined denominators", {
  expect_equal(chopin.BMF:::safe_ratio(c(0, 1, 1, 2), c(1, 0, NA, 4)),
               c(0, NA_real_, NA_real_, .5))
})

test_that("diet-weighted concentrations never treat missing weights as zero", {
  expect_equal(chopin.BMF:::weighted_diet_mean(c(2, 6), c(.1,.3)), 5)
  expect_true(is.na(chopin.BMF:::weighted_diet_mean(c(2, 6), c(0,0))))
  expect_true(is.na(chopin.BMF:::weighted_diet_mean(c(2, 6), c(.1,NA))))
})

