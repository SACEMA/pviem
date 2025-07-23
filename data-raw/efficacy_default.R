## code to prepare `efficacy_default` dataset goes here
efficacy_default <- readr::read_csv("data-raw/efficacy_default.csv")
usethis::use_data(efficacy_default, overwrite = TRUE)
