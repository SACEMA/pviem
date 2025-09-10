efficacy_default <- readr::read_csv("data-raw/efficacy_default.csv")
preprocessed_efficacy_default <- preprocess_efficacy(efficacy_default, preprocessed_dummy_vs)

write.csv(preprocessed_efficacy_default, "data-raw/preprocessed_efficacy_default.csv", row.names = FALSE)

usethis::use_data(efficacy_default, overwrite = TRUE, compress = "xz")
usethis::use_data(preprocessed_efficacy_default, overwrite = TRUE, compress = "xz")
