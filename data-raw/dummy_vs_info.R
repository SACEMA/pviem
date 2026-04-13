dummy_vs_info <- data.frame(
  vaccine = c("OPV", "OPV", "IPV", "IPV"),
  dose_num = c(0, 1, 1, 2),
  age = c(0, 6, 6, 6),
  age_unit = c("week", "week", "week", "month")
)
prep_dummy_vs_info <- preprocess_vs_info(dummy_vs_info)
data.table::setDF(prep_dummy_vs_info)

data.table::fwrite(dummy_vs_info, here::here("data-raw/dummy_vs_info.csv"))
data.table::fwrite(prep_dummy_vs_info, here::here("data-raw/prep_dummy_vs_info.csv"))

usethis::use_data(dummy_vs_info, overwrite = TRUE, compress = "xz")
usethis::use_data(prep_dummy_vs_info, overwrite = TRUE, compress = "xz")
