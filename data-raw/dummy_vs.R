library(dplyr)

dummy_vs <- data.frame(
  vaccine = c("OPV", "OPV", "IPV", "IPV"),
  dose_num = c(0, 1, 1, 2),
  age = c(0, 6, 6, 6),
  age_unit = c("week", "week", "week", "month")
)
preprocessed_dummy_vs <- preprocess_vs(dummy_vs)

write.csv(dummy_vs, "data-raw/dummy_vs.csv", row.names = FALSE)
write.csv(preprocessed_dummy_vs, "data-raw/preprocessed_dummy_vs.csv", row.names = FALSE)

usethis::use_data(dummy_vs, overwrite = TRUE, compress = "xz")
usethis::use_data(preprocessed_dummy_vs, overwrite = TRUE, compress = "xz")
