test_that("publication inventory follows current decisions and canonical identifiers", {
  labels <- utils::read.csv(system.file("extdata", "chemical_inventory_labels.csv",
    package = "chopin.BMF", mustWork = TRUE), colClasses = "character",
    na.strings = character(), check.names = FALSE)
  decisions <- chopin.BMF::compound_decisions
  metadata <- chopin.data::contam_info
  inventory <- chopin.BMF:::build_chemical_inventory(labels, decisions, metadata)

  expect_equal(nrow(inventory), 52L)
  expect_equal(sum(inventory$excluded), 20L)
  expect_equal(sum(!inventory$excluded), 32L)
  expect_identical(inventory$Acronym_display[inventory$compound_name == "PFBA"], "*PFBA")
  expect_identical(inventory$CAS[inventory$compound_name == "PFDS"], "335-77-3")
  bad_cas <- labels
  bad_cas$CAS[bad_cas$compound_name == "PFDS"] <- "355-77-3"
  expect_error(chopin.BMF:::build_chemical_inventory(bad_cas, decisions, metadata), "CAS check digit")
  expect_error(chopin.BMF:::build_chemical_inventory(labels[-1, ], decisions, metadata),
               "Missing labels")
  expect_error(chopin.BMF:::build_chemical_inventory(rbind(labels, labels[1, ]), decisions, metadata),
               "duplicated")
  bad <- decisions
  bad$excluded[1] <- NA
  expect_error(chopin.BMF:::build_chemical_inventory(labels, bad, metadata), "exclusion decisions")
  expect_error(chopin.BMF:::build_chemical_inventory(labels, decisions,
    metadata[metadata$chemical != "PFBA", ]), "Unknown canonical compounds")
})
