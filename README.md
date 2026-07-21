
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
# install.packages("devtools")
devtools::install_github("SACEMA/pviem", build_vignettes = TRUE, dependencies = TRUE)
```

## Example

This is a basic example which shows you how to estimate population
immunity based on simulated data provided in the package. For more
details, please see the package vignettes.

``` r
library(pviem)
library(dplyr)

config_pviem(admin = c("prov_code", "dist_code"))

immunity_n <- compute_immunity_samples(
  n_samples = 5,
  ri_data = dummy_yearly_ri_data,
  vs_info = prep_dummy_vs_info,
  efficacy = prep_dummy_efficacy,
  birth_seasonality = dummy_birth_seasonality,
  neighbors = get_neighbors(fakeland, admin_cols = c("admin1_code", "admin2_code")),
  max_level = 3,
  imputation_mode = "stochastic",
  sample_mode = "uniform",
  seed = 42
) %>%
  summarize_immunity_samples() %>%
  mutate(type = factor(type, levels = c("mucosal", "humoral")))
```

We can visualize the immunity estimates for selected districts.

``` r
library(ggplot2)

imm_color_scheme <- c(
  mucosal = "#0072B2",
  humoral = "#D55E00"
  # mucosal = "#66a61e",
  # humoral = "#7570b3"
)

immunity_n[
  dist_code %in% c("A01", "B01", "C01", "D01") & serotype == "PV1"
] |>
  ggplot(aes(x = year, y = .mean, color = type, fill = type)) +
  geom_line() +
  geom_point(size = .75) +
  # geom_ribbon(aes(ymin = .ci95l, ymax = .ci95u), alpha = 0.65, color = NA) +
  geom_errorbar(aes(ymin = .ci95l, ymax = .ci95u), width = 0.25, linewidth = 0.5) +
  facet_wrap(~dist_code, scales = "free_y") +
  scale_x_continuous(breaks = scales::breaks_width(2)) +
  scale_color_manual(values = imm_color_scheme) +
  scale_fill_manual(values = imm_color_scheme) +
  theme_minimal() +
  labs(
    title = "PV1 immunity estimates in some districts of Fakeland",
    subtitle = "Mean and 95% CI by birth cohort",
    x = "Birth year",
    y = "Immunity",
    color = "Immunity type",
    fill = "Immunity type"
  )
```

<img src="man/figures/README-plot-1.png" alt="" width="100%" />

## Getting help

If you encounter a clear bug, please file an issue with a minimal
reproducible example on
[GitHub](https://github.com/SACEMA/pviem/issues). We strongly recommend
using it for another vaccine-preventable disease and report any issues
you encounter.
