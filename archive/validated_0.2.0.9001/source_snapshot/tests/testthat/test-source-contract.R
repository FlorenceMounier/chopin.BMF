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

test_that("diet selection excludes non-eligible records and preserves legacy counts", {
  d <- chopin.BMF:::prepare_diet_observations(chopin.data::soles_stomach,
    chopin.data::species_classif)
  expect_equal(nrow(d$retained), 347)
  expect_equal(length(unique(d$retained$sample_TAG)), 124)
  expect_equal(length(unique(d$retained$species)), 26)
  expect_equal(sum(d$retained$N_tract), 1509)
  expect_true(all(d$retained$eligible_prey))
  expect_false("Nematoda" %in% d$retained$species)
})

test_that("selected individual biometrics are distinct from pooled chemistry", {
  x <- chopin.BMF:::summarise_g0_biometrics(chopin.data::soles_samples,
      chopin.data::soles_G0_pools_biometrics)
  expect_equal(x$n_pools, 10)
  expect_equal(x$n_individuals, 98)
  expect_equal(x$median_length, 10.5)
  expect_equal(x$median_ww, 8.9159)
  expect_true(x$length_q16 <= x$median_length && x$median_length <= x$length_q84)
})
