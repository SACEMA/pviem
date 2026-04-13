efficacy_default <- data.table::fread("data-raw/efficacy_default.csv")
prep_dummy_efficacy <- preprocess_efficacy(efficacy_default, dummy_vs_info)

data.table::setDF(efficacy_default)
data.table::setDF(prep_dummy_efficacy)

data.table::fwrite(prep_dummy_efficacy, here::here("data-raw/prep_dummy_efficacy.csv"))

usethis::use_data(efficacy_default, overwrite = TRUE, compress = "xz")
usethis::use_data(prep_dummy_efficacy, overwrite = TRUE, compress = "xz")
