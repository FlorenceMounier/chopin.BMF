# Contextual inventory only: no isotope re-normalization or trophic position model.
# Runs from package root. The source schema preserves protocols and values.
suppressPackageStartupMessages(library(dplyr))
data("isotopes", package = "chopin.data", envir = environment())
source("R/source_contract.R", local = TRUE)
require_columns(isotopes, c("source", "matrix", "isotope_protocol", "isotope_material",
                            "isotope_lipid_treatment", "class", "delta13C_value_type"), "isotopes")
summary <- isotopes |>
  count(source, matrix, class, isotope_protocol, isotope_material,
        isotope_lipid_treatment, delta13C_value_type, name = "n_records")
readr::write_csv(summary, "results/isotope_protocol_inventory.csv")
message("Isotopes inventoried by source/protocol; no pooling or additional adjustment.")
