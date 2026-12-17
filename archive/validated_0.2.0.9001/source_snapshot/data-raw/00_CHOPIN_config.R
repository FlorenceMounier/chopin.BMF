# CHOPIN reference study. Other age classes and seasons are separate studies.
SOLE_SEASON <- "autumn"
SAVE_TO_PACKAGE <- TRUE
CENSOR_LIMIT <- 80
MIN_N <- 3L
MIN_UNCENSORED <- 2L
MIN_FISH_PER_TAXON <- 3L
REFERENCE_SIPHON <- 0.0375
SIPHON_FACTORS <- sort(unique(c(seq(0.02, 0.05, by = 0.005), REFERENCE_SIPHON)))
FOCUS_SCENARIO <- "mle"
