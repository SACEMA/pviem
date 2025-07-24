## code to prepare `efficacy_default` dataset goes here
path <- "data-raw/efficacy_default.csv"
ppath <- "data-raw/preprocessed_efficacy_default.csv"
# load_dummy_data("dummy_vs")
efficacy_default <- readr::read_csv(path)
preprocessed_efficacy_default <- preprocess_efficacy(efficacy_default, preprocessed_dummy_vs)

write.csv(preprocessed_efficacy_default, ppath, row.names = FALSE)

usethis::use_data(efficacy_default, overwrite = TRUE, compress = "xz")
usethis::use_data(preprocessed_efficacy_default, overwrite = TRUE, compress = "xz")
