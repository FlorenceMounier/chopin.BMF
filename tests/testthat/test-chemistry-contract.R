test_that("canonical source status is explicit and keys are unique", {
  x <- chopin.data::contaminant_concentrations
  expect_silent(chopin.BMF:::validate_chemistry(x))
  expect_error(chopin.BMF:::validate_chemistry(rbind(x, x[1, ])), "duplicated")
  bad <- x
  i <- which(bad$censored %in% TRUE)[1]
  bad$loq[i] <- NA_real_
  expect_error(chopin.BMF:::validate_chemistry(bad), "LOQ")
})

test_that("focused chemistry preserves missingness, estimates and LOQs", {
  a <- chopin.BMF:::prepare_bmf_chemistry(chopin.data::contaminant_concentrations,
    chopin.data::soles_samples, chopin.data::benthos_samples)
  expect_equal(nrow(a$metadata), 60)
  expect_equal(nrow(a$all), 3120)
  expect_equal(nrow(a$available), 2790)
  expect_equal(sum(a$available$censored), 1132)
  expect_equal(sum(a$available$estimated), 6)
  expect_equal(sum(a$all$observation_status == "missing"), 330)
  i <- a$available$family != "PFAS" & a$available$censored
  expect_equal(a$available$loq[i],
    a$available$loq_source_value[i] / (a$available$lip_dw_percent[i] / 100))
  expect_true(all(is.na(a$available$concentration[a$available$censored])))
  for (method in c("LB", "MB", "UB")) {
    z <- chopin.data::substitute_censored(a$all, method)
    expect_true(all(is.na(z$concentration_used[is.na(z$censored)])))
    expect_equal(z$concentration_used[z$estimated %in% TRUE],
      z$concentration[z$estimated %in% TRUE])
  }
})

