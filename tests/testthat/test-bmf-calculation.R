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

