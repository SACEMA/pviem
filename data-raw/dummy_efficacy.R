library(dplyr)

dummy_efficacy <- tibble(
  type = c("per-dose", "n doses", "n_doses", "per dose", "per-dose", "perdose",
           "n-doses", "n-doses"),
  serotype = c("PV13", "PV2", "PV2", "PV1", "PV1", "PV3", "PV123", "PV123"),
  vaccine_type = c("tOPV", "tOPV", "tOPV", "bOPV", "bOPV", "bOPV", "IPV", "IPV"),
  dose_num = c(0, 0, 1, 0, 1, 0, 1, 2),
  efficacy = c(0.55, 0.5, 0.7, 0.6, 0.5, 0.5, 0.75, 0.9),
  from = c(2010, 2010, 2010, 2017, 2017, 2017, 2010, 2010),
  to = c(2016, 2016, 2016, 2024, 2024, 2024, 2024, 2024)
)

# Generate and save dummy birth data
path <- "data-raw/dummy_efficacy.csv"
write.csv(dummy_efficacy, path, row.names = FALSE)

usethis::use_data(dummy_efficacy, overwrite = TRUE, compress = "xz")
