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
compute_immunity_sample <- function(known_doses, doses_ratio, shift_prop_df, efficacy, neighbors, max_level, sample_pair,
                                    sample_mode = "uniform", shift_mode = "full", hed_pair_ref = "birth",
                                    hed_assumption = "redistribute", dd_assumption = "organised", quiet = TRUE) {
  known_doses %>%
    boot_doses(doses_ratio, sample_pair, sample_mode) %>%
    shift_doses(shift_prop_df, shift_mode) %>%
    handle_extra_doses(neighbors, max_level, hed_pair_ref, hed_assumption, quiet) %>%
    compute_immunity(efficacy, dd_assumption)
}

#' @rdname compute_immunity_sample
#' @param n_samples The number of samples to compute.
#' @param seed A seed for reproducibility as described in [furrr::furrr_options()].
#'
#' @note
#' When `furrr` package is installed and `plan(multisession)` or friends is set, the `compute_immunity_samples()` will compute
#' the samples in parallel. This makes the computation faster.
#'
#' @export
#'
compute_immunity_samples <- function(n_samples, known_doses, live_births, birth_distro = NULL, vs_info, efficacy,
                                     neighbors, max_level, sample_pair = NULL, sample_mode = "uniform", shift_mode = "full",
                                     hed_pair_ref = "birth", hed_assumption = "redistribute", dd_assumption = "organised",
                                     quiet = TRUE, seed = TRUE) {

  doses_ratio <- compute_doses_ratio(known_doses, live_births, sample_pair)
  dist_codes <- if (is.null(birth_distro)) known_doses$dist_code |> unique()
  shift_prop_df <- compute_shift_prop(vs_info, dist_codes = dist_codes, birth_distro = birth_distro)
  dose_ids <- names(known_doses) |> stringr::str_subset(patterns$dose_id)
  sample_pair <- sample_pair %||% get_default_sample_pair(dose_ids)

  if (requireNamespace("furrr", quietly = TRUE)) {
    map_options <- furrr::furrr_options(
      globals = TRUE, packages = c("dplyr", "tidyr", "stringr"), seed = seed
    )

    1:n_samples %>%
      furrr::future_map(\(i) compute_immunity_sample(
        known_doses    = known_doses,
        doses_ratio    = doses_ratio,
        shift_prop_df  = shift_prop_df,
        efficacy       = efficacy,
        neighbors      = neighbors,
        max_level      = max_level,
        sample_pair    = sample_pair,
        sample_mode    = sample_mode,
        shift_mode     = shift_mode,
        hed_pair_ref   = hed_pair_ref,
        hed_assumption = hed_assumption,
        dd_assumption  = dd_assumption,
        quiet = quiet) %>%
          mutate(boot = i, .before = "dist_code"),
        .options = map_options) %>%
      purrr::list_rbind()

    } else {

      1:n_samples %>%
        purrr::map(\(i) compute_immunity_sample(
          known_doses    = known_doses,
          doses_ratio    = doses_ratio,
          shift_prop_df  = shift_prop_df,
          efficacy       = efficacy,
          neighbors      = neighbors,
          max_level      = max_level,
          sample_pair    = sample_pair,
          sample_mode    = sample_mode,
          shift_mode     = shift_mode,
          hed_pair_ref   = hed_pair_ref,
          hed_assumption = hed_assumption,
          dd_assumption  = dd_assumption,
          quiet = quiet) %>%
            mutate(boot = i, .before = "dist_code")) %>%
        purrr::list_rbind()
  }
}
