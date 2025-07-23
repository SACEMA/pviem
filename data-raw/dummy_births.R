library(dplyr)

make_dummy_births <- function(shapefile, years = 2015:2022, birth_range = c(100, 500), seed = 42) {
  set.seed(seed)

  dist_codes <- shapefile$admin2_code
  n <- length(dist_codes) * length(years)

  # Base dataframe
  df <- expand.grid(
    dist_code = dist_codes,
    year = years
  ) %>%
    arrange(dist_code, year)

  # Simulate live_births per district-year (100–500)
  df$live_births <- sample(birth_range[1]:birth_range[2], n, replace = TRUE)

  df
}

# Generate and save dummy birth data
load_dummy_data("fakeland")
dummy_births <- make_dummy_births(
  fakeland, years = 2010:2024, birth_range = c(3000, 5000),
)

path <- "data-raw/dummy_births.csv"
write.csv(dummy_births, path, row.names = FALSE)

usethis::use_data(dummy_births, overwrite = TRUE, compress = "xz")
