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

