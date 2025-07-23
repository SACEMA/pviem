# Create a monthly dummy birth distribution dataset for each district
library(dplyr)
library(purrr)

softmax <- function(x) {
  exp_x <- exp(x - max(x))  # numerical stability
  exp_x / sum(exp_x)
}

make_dummy_birth_distro <- function(shapefile, seed = 42) {
  set.seed(seed)

  dist_codes <- shapefile$admin2_code %>% unique()

  birth_distro <- dist_codes %>%
    map(\(dist_code) tibble(
        dist_code = dist_code,
        month = 1:12,
        birth_prop = runif(12, 0, 1)
      ) %>%
        # mutate(birth_prop = birth_prop / sum(birth_prop)) # Normalize to sum to 1
        mutate(birth_prop = softmax(birth_prop)) # Normalize to sum to 1
    ) %>%
    list_rbind()

  birth_distro
}

# Generate and save dummy birth distribution data
load_dummy_data("fakeland")
dummy_birth_distro <- make_dummy_birth_distro(fakeland)

path <- "data-raw/dummy_birth_distro.csv"
write.csv(dummy_birth_distro, path, row.names = FALSE)

usethis::use_data(dummy_birth_distro, overwrite = TRUE, compress = "xz")
