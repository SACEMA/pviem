library(dplyr)

softmax <- function(x) {
  exp_x <- exp(x - max(x)) # numerical stability
  exp_x / sum(exp_x)
}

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

make_dummy_birth_seasonality <- function(births, seed = 42) {
  set.seed(seed)

  yr <- births$year |> unique() |> sample(1)
  births %>%
    filter(year == yr) %>%
    group_by(dist_code) %>%
    group_modify(
      ~ {
        tibble(
          month = seq_len(12),
          births = cos(seq(0, 4 * pi, length.out = 12)) + stats::rnorm(12, 0, 0.05)
        ) %>%
          mutate(
            births = .x$live_births * softmax(births)
          )
      }
    ) %>%
    ungroup()
}

# # Generate and save dummy birth data
# load_dummy_data("fakeland")
dummy_live_births <- make_dummy_births(
  fakeland,
  years = 2010:2024,
  birth_range = c(3000, 5000),
)
dummy_birth_seasonality <- make_dummy_birth_seasonality(dummy_live_births)

write.csv(dummy_live_births, "data-raw/dummy_live_births.csv", row.names = FALSE)
write.csv(dummy_birth_seasonality, "data-raw/dummy_birth_seasonality.csv", row.names = FALSE)

usethis::use_data(dummy_live_births, overwrite = TRUE, compress = "xz")
usethis::use_data(dummy_birth_seasonality, overwrite = TRUE, compress = "xz")
