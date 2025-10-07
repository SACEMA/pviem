
<!-- README.md is generated from README.Rmd. Please edit that file -->

# pviem

<!-- badges: start -->

[![R-CMD-check](https://github.com/SACEMA/pviem/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/SACEMA/pviem/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/SACEMA/pviem/graph/badge.svg)](https://app.codecov.io/gh/SACEMA/pviem)
<!-- badges: end -->

## Overview

The goal of pviem is to make it easy to estimate population immunity to
poliovirus using diverse data sources such as routine immunization, live
birth, vaccine effectiveness, etc. It is also intended to be flexible
enough to be used for diverse vaccination schedules. Although the
package is currently focused on poliovirus, its modular structure makes
it possible to be used for other vaccine-preventable diseases.

## Installation

You can install the development version of pviem from
[GitHub](https://github.com/SACEMA/pviem) with:

``` r
# install.packages("pak")
pak::pak("SACEMA/pviem")
```

## Example

This is a basic example which shows you how to estimate population
immunity based on simulated data provided in the package. For more
details, please see the package
[vignettes](https://sacema.github.io/pviem/).

``` r
library(pviem)
library(dplyr)
#> 
#> Attaching package: 'dplyr'
#> The following objects are masked from 'package:stats':
#> 
#>     filter, lag
#> The following objects are masked from 'package:base':
#> 
#>     intersect, setdiff, setequal, union

immunity_n <- compute_immunity_samples(
  n_samples = 2,
  ri_data = dummy_ri_data,
  live_births = dummy_live_births,
  birth_seasonality = dummy_birth_seasonality,
  vs_info = prep_dummy_vs_info,
  efficacy = prep_efficacy_default,
  neighbors = get_neighbors(fakeland, "admin2_code"),
  max_level = 3,
  imputation_mode = "stochastic",
  sample_mode = "uniform",
  per_imm_type = TRUE,
  quiet = TRUE,
  seed = 42
) %>%
  summarize_immunity_samples() %>%
  mutate(type = factor(type, levels = c("mucosal", "humoral")))
```

We can visualize the immunity estimates using a shapefile also provided
in the package.

``` r
library(ggplot2)

fakeland %>%
  left_join(
    immunity_n %>% filter(year == 2015),
    by = c("admin2_code" = "dist_code")
  ) %>%
  ggplot() +
  geom_sf(aes(fill = .mean)) +
  facet_grid(type ~ serotype) +
  scale_fill_gradient(
    name = "Immunity",
    low = "#fee5d9",
    high = "#a50f15"
  ) +
  theme_minimal() +
  theme(axis.title = element_blank(), axis.text = element_blank()) +
  labs(
    title = "Immunity estimates in Fakeland",
    subtitle = "By serotype and immunity type for 2015 birth cohort"
  )
```

<img src="man/figures/README-plot-1.png" width="100%" />

## Getting help

If you encounter a clear bug, please file an issue with a minimal
reproducible example on
[GitHub](https://github.com/SACEMA/pviem/issues). We strongly recommend
using it for another vaccine-preventable disease and report any issues
you encounter.
