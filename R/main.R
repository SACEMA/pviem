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
#'  The returned data frame is the same as the one returned by [compute_immunity_by_type()] with the addition of a `sample` column for
#'  `compute_immunity_samples()` which indicates the sample number.
#'
#' @export
#'
compute_immunity_sample <- function(
  ri_data,
  doses_ratio,
  shift_prop,
  efficacy,
  neighbors,
  max_level = 1,
  sample_pair = NULL,
  imputation_mode = NULL,
  sample_mode = NULL,
  bandwidth = 1.0,
  zero.rm = TRUE,
  ...,
  shift_mode = "full",
  hed_pair_ref = "birth",
  hed_assumption = "redistribute",
  dd_assumption = "organised",
  vax_imm_type = NULL,
  rho = .5,
  per_imm_type = FALSE,
  quiet = TRUE
) {
  sample_pair <- sample_pair %||%
    get_default_sample_pair(ri_data = ri_data)

  immunity_sample <- ri_data %>%
    # boot_doses(doses_ratio, sample_pair, sample_mode) %>%
    impute_missing_doses(doses_ratio, sample_pair, imputation_mode, sample_mode, bandwidth, zero.rm, ...) %>%
    shift_doses(shift_prop, shift_mode) %>%
    handle_extra_doses(neighbors, max_level, hed_pair_ref, hed_assumption, quiet) %>%
    compute_immunity(efficacy, dd_assumption)

  if (per_imm_type) {
    immunity_sample %>% compute_immunity_by_type(vax_imm_type, rho)
  } else {
    immunity_sample
  }
}

#' @rdname compute_immunity_sample
#' @param n_samples The number of samples to compute. The default is 1. This argument is only used in 'stochastic' imputation mode.
#' @param seed A seed for reproducibility as described in [furrr::furrr_options()].
#'
#' @note
#' When `furrr` package is installed and `plan(multisession)` or friends is set, the `compute_immunity_samples()` will compute
#' the samples in parallel. This makes the computation faster.
#'
#' @export
#'
compute_immunity_samples <- function(
  n_samples = 1,
  ri_data,
  live_births,
  birth_distro = deprecated(),
  birth_seasonality = NULL,
  vs_info,
  efficacy,
  neighbors,
  max_level = 1,
  sample_pair = NULL,
  imputation_mode = NULL,
  sample_mode = NULL,
  bandwidth = 1.0,
  zero.rm = TRUE,
  ...,
  shift_mode = "full",
  hed_pair_ref = "birth",
  hed_assumption = "redistribute",
  dd_assumption = "organised",
  vax_imm_type = NULL,
  rho = .5,
  per_imm_type = FALSE,
  quiet = TRUE,
  seed = TRUE
) {
  if (lifecycle::is_present(birth_distro)) {
    lifecycle::deprecate_warn("0.0.0", "compute_shift_prop(birth_distro)", "compute_shift_prop(birth_seasonality)")
    birth_seasonality <- birth_distro %>%
      dplyr::rename(births = birth_prop)
  }
  imputation_mode = match.arg(imputation_mode, choices = imputation_mode_options)

  # Data validation
  validate_all_data(
    vs_info = vs_info,
    efficacy = efficacy,
    ri_data = ri_data,
    live_births = live_births,
    birth_seasonality = birth_seasonality
  )

  # dose_names <- names(ri_data) |> stringr::str_subset(patterns$dose_id)
  dose_names <- intersect(unique(vs_info$dose), names(ri_data))
  sample_pair <- sample_pair %||% get_default_sample_pair(dose_names = dose_names)
  doses_ratio <- compute_doses_ratio(ri_data, live_births, sample_pair)
  dist_codes <- if (is.null(birth_seasonality)) unique(ri_data$dist_code)
  shift_prop <- compute_shift_prop(vs_info, dist_codes = dist_codes, birth_seasonality = birth_seasonality)

  if (n_samples > 1 & imputation_mode != 'deterministic' & requireNamespace("furrr", quietly = TRUE)) {
    map_options <- furrr::furrr_options(
      globals = TRUE,
      packages = c("dplyr", "tidyr", "stringr"),
      seed = seed
    )
    seq_len(n_samples) %>%
      furrr::future_map(
        \(i) {
          compute_immunity_sample(
            ri_data = ri_data,
            doses_ratio = doses_ratio,
            shift_prop = shift_prop,
            efficacy = efficacy,
            neighbors = neighbors,
            max_level = max_level,
            sample_pair = sample_pair,
            imputation_mode = imputation_mode,
            sample_mode = sample_mode,
            bandwidth = bandwidth,
            zero.rm = zero.rm,
            ... = ...,
            shift_mode = shift_mode,
            hed_pair_ref = hed_pair_ref,
            hed_assumption = hed_assumption,
            dd_assumption = dd_assumption,
            vax_imm_type = vax_imm_type,
            rho = rho,
            per_imm_type = per_imm_type,
            quiet = quiet
          ) %>%
            mutate(sample = i, .before = "dist_code")
        },
        .options = map_options
      ) %>%
      purrr::list_rbind()
  } else if (imputation_mode != 'deterministic') {
    seq_len(n_samples) %>%
      purrr::map(\(i) {
        compute_immunity_sample(
          ri_data = ri_data,
          doses_ratio = doses_ratio,
          shift_prop = shift_prop,
          efficacy = efficacy,
          neighbors = neighbors,
          max_level = max_level,
          sample_pair = sample_pair,
          imputation_mode = imputation_mode,
          sample_mode = sample_mode,
          bandwidth = bandwidth,
          zero.rm = zero.rm,
          ... = ...,
          shift_mode = shift_mode,
          hed_pair_ref = hed_pair_ref,
          hed_assumption = hed_assumption,
          dd_assumption = dd_assumption,
          vax_imm_type = vax_imm_type,
          rho = rho,
          per_imm_type = per_imm_type,
          quiet = quiet
        ) %>%
          mutate(sample = i, .before = "dist_code")
      }) %>%
      purrr::list_rbind()
  } else {
    sample_mode_options[[imputation_mode]] %>%
      purrr::map(\(sample_mode_det) {
        compute_immunity_sample(
          ri_data = ri_data,
          doses_ratio = doses_ratio,
          shift_prop = shift_prop,
          efficacy = efficacy,
          neighbors = neighbors,
          max_level = max_level,
          sample_pair = sample_pair,
          imputation_mode = imputation_mode,
          sample_mode = sample_mode_det,
          # bandwidth = bandwidth,
          zero.rm = zero.rm,
          # ... = ...,
          shift_mode = shift_mode,
          hed_pair_ref = hed_pair_ref,
          hed_assumption = hed_assumption,
          dd_assumption = dd_assumption,
          vax_imm_type = vax_imm_type,
          rho = rho,
          per_imm_type = per_imm_type,
          quiet = quiet
        ) %>%
          mutate(sample = sample_mode_det, .before = "dist_code")
      }) %>%
      purrr::list_rbind()
  }
}


#' Summarize immunity samples
#'
#' Compute summary statistics for immunity samples.
#'
#' @param immunity_samples A data frame containing immunity estimates samples as the return value of [compute_immunity_samples()].
#'
#' @return A data frame containing summary statistics (eg. mean, sd, median, 95% CI) of immunity estimates
#' by district, year, serotype and immunity type.
#'
#' @export
#'
summarize_immunity_samples <- function(immunity_samples) {
  immunity_samples %>%
    dplyr::summarise(
      .mean = mean(immunity_level),
      .sd = stats::sd(immunity_level),
      .median = stats::median(immunity_level),
      lower = stats::quantile(immunity_level, 0.025),
      upper = stats::quantile(immunity_level, 0.975),
      n = n(),
      .se = .sd / sqrt(n),
      .ci95l = .mean - stats::qt(0.975, df = n - 1) * .se,
      .ci95u = .mean + stats::qt(0.975, df = n - 1) * .se,
      live_births = dplyr::first(live_births),
      .by = c('dist_code', 'year', 'serotype', 'type')
    ) %>%
    select(-c(n, .se))
}
