efficacy_default <- readr::read_csv("data-raw/efficacy_default.csv")
prep_efficacy_default <- preprocess_efficacy(efficacy_default, prep_dummy_vs_info)

write.csv(prep_efficacy_default, "data-raw/prep_efficacy_default.csv", row.names = FALSE)

usethis::use_data(efficacy_default, overwrite = TRUE, compress = "xz")
usethis::use_data(prep_efficacy_default, overwrite = TRUE, compress = "xz")
