library(dplyr)

dummy_vs <- data.frame(
  vaccine = c("OPV", "OPV", "IPV", "IPV"),
  dose_num = c(0, 1, 1, 2),
  age = c(0, 6, 6, 6),
  age_unit = c("week", "week", "week", "month")
)

# Generate and save dummy birth data
path <- "data-raw/dummy_vs.csv"
write.csv(dummy_vs, path, row.names = FALSE)

usethis::use_data(dummy_vs, overwrite = TRUE, compress = "xz")
