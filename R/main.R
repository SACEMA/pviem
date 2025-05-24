#' Compute immunity coverage
#'
#' @description
#'  - `compute_immunity_sample()`: Compute one immunity coverage sample.
#'  - `compute_immunity_samples()`: Compute multiple immunity coverage samples based in parallel if possible.
#'
#' @inheritParams commonParams
#'
#' @return
#'  - `compute_immunity_sample()`: A data frame representing a single immunity coverage sample per district, year and vaccine.
#'  - `compute_immunity_samples()`: A data frame containing multiple immunity coverage samples by calling `compute_immunity_sample()`
#'    multiple times. The number of samples is determined by the `n_samples` argument.
#'
#'  The returned data frame is the same as the one returned by[compute_immunity()] with the addition of a `boot` column for
#'  `compute_immunity_samples()` which indicates the sample number.
#'
#' @export
#'
compute_immunity_sample <- function(known_doses, doses_ratio, vs_info, efficacy, neighbors, max_level, sample_pair,
                                    sample_mode = "uniform", shift_mode = "full", rd_pair_ref = "birth",
                                    rd_assumption = "neighbor", dd_assumption = "organised", quiet = TRUE) {
  known_doses %>%
    boot_doses(doses_ratio, sample_pair, sample_mode) %>%
    shift_doses(vs_info, shift_mode) %>%
    redistribute_extra_doses(neighbors, max_level, rd_pair_ref, rd_assumption, quiet) %>%
    compute_immunity(efficacy, dd_assumption)
}

#' @rdname compute_immunity_sample
#' @param n_samples The number of samples to compute.
#' @param seed A seed for reproducibility.
#'
#' @note
#' When `furrr` package is installed and `plan(multisession)` or friends is set, the `compute_immunity_sample` will compute
#' the samples in parallel. This makes the computation faster.
#'
#' @export
#'
compute_immunity_samples <- function(n_samples, known_doses, vs_info, efficacy, neighbors, max_level, sample_pair,
                                     sample_mode = "uniform", shift_mode = "full", rd_pair_ref = "birth",
                                     rd_assumption = "neighbor", dd_assumption = "organised", quiet = TRUE, seed = 42) {

  doses_ratio <- compute_boot_sample(known_doses, live_births, sample_pair)

  map_fun <- if (requireNamespace("furrr", quietly = TRUE)) {
    furrr::future_map
  } else {
    purrr::map
  }
  map_options <- if (requireNamespace("furrr", quietly = TRUE)) {
    furrr::furrr_options(
      globals = TRUE,
      packages = c("dplyr", "tidyr", "stringr"),
      seed = seed
    )
  } else {
    NULL
  }
  # if (requireNamespace("furrr", quietly = TRUE)) {
  #   map_options <- furrr::furrr_options(
  #     globals = TRUE, packages = c("dplyr", "tidyr", "stringr"), seed = seed
  #   )

    1:n_samples %>%
      furrr::future_map(\(i) compute_immunity_sample(
        known_doses = known_doses,
        doses_ratio = doses_ratio,
        vs_info = vs_info,
        efficacy = efficacy,
        neighbors = neighbors,
        max_level = max_level,
        sample_pair = sample_pair,
        sample_mode = sample_mode,
        shift_mode = shift_mode,
        rd_pair_ref = rd_pair_ref,
        rd_assumption = rd_assumption,
        dd_assumption = dd_assumption,
        quiet = quiet) %>%
          mutate(boot = i, .before = "dist_code"),
        .options = map_options) %>%
      purrr::list_rbind()
  # } else {
  #   1:n_samples %>%
  #     purrr::map(\(i) compute_immunity_sample(
  #       known_doses = known_doses,
  #       doses_ratio = doses_ratio,
  #       vs_info = vs_info,
  #       efficacy = efficacy,
  #       neighbors = neighbors,
  #       max_level = max_level,
  #       sample_pair = sample_pair,
  #       sample_mode = sample_mode,
  #       shift_mode = shift_mode,
  #       rd_pair_ref = rd_pair_ref,
  #       rd_assumption = rd_assumption,
  #       dd_assumption = dd_assumption,
  #       quiet = quiet) %>%
  #         mutate(boot = i, .before = "dist_code")
  #     ) %>%
  #     purrr::list_rbind()
  # }
}
