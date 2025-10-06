#' Missing doses imputation
#'
#' Impute missing doses based on the ratios in `doses_ratio` and the doses count in `ri_data` with respect to the pair of doses
#' in `sample_pair`.
#'
#' @inheritParams commonParams
#' @inherit compute_doses_ratio
#'
#' @return A data frame containing the `ri_data` with missing values filled.
#'
#' @seealso [compute_doses_ratio()], [validate_ri_data()], [get_default_sample_pair()], [shift_doses()],
#' [compute_immunity_sample()]
#'
#' @export
#'
impute_missing_doses <- function(
  ri_data,
  doses_ratio,
  sample_pair = NULL,
  imputation_mode = NULL,
  sample_mode = NULL,
  bandwidth = 1.0,
  zero.rm = TRUE,
  ...
) {
  imputation_mode <- match.arg(imputation_mode, choices = .imputation_mode_options)
  dot_args <- rlang::list2(...)

  # Handle sample_mode validation based on imputation_mode
  if (imputation_mode == "custom") {
    if (!is.function(sample_mode)) {
      abort_bad_arg(
        arg = "For imputation_mode = 'custom' , sample_mode",
        must = "be provided as a function",
        not = sample_mode
      )
    }
    abort_bad_function_signature(
      fun = sample_mode,
      required_args = c('r', 'na_idx', 'notnull_idx'),
      test_cases = list(
        list(r = sample(3, 5, T) / 2, description = "NA handling test 1"),
        list(r = c(1, sample(c(seq_len(3) - 1, NA, NA) / 1.5, 8, T)), description = "NA handling test 2"),
        list(r = c(1, sample(c(seq_len(3) - 1, NA, NA) / 1.5, 12, T)), description = "NA handling test 3")
      ) |>
        lapply(\(tc) {
          create_test_case(
            input_data = list(
              r = tc$r,
              na_idx = which(is.na(tc$r)),
              notnull_idx = which(is.finite(tc$r) & (!zero.rm | tc$r != 0))
            ),
            checks = list(
              quote(is.numeric(output)),
              quote(length(output) %in% c(length(r[na_idx]), 1)),
              quote(!any(is.na(output)))
              # quote(all(output[notnull_idx] == r[notnull_idx]))
            ),
            description = tc$description
          )
        }),
      no_extra_args = FALSE
    )
  } else {
    sample_mode <- match.arg(sample_mode, choices = .sample_mode_options[[imputation_mode]])

    if (sample_mode == "gaussian") {
      if (bandwidth <= 0) {
        abort_bad_arg(
          arg = "bandwidth",
          must = "be a positive value"
        )
      } else if (bandwidth < .5) {
        rlang::warn(
          'pviem_small_bandwidth_warn',
          message = "bandwidth < 0.5 might be too small for gaussian sampling. The sampling might be very localised.",
          bandwidth = bandwidth
        )
      }
    }
  }
  sample_pair <- sample_pair %||% get_default_sample_pair(ri_data = ri_data)

  ri_data %>%
    left_join(
      doses_ratio,
      by = c("dist_code", "year"),
      suffix = c("", "_ratio")
    ) %>%
    group_by(dist_code) %>%
    arrange(year, .by_group = TRUE) %>%
    group_modify(
      ~ {
        for (dose in names(sample_pair)) {
          .x[dose] <- do.call(
            sampler,
            rlang::list2(
              r = .x[[stringr::str_c(dose, "_ratio")]],
              x = .x[[dose]],
              den = .x[[sample_pair[[dose]]]],
              imputation_mode = imputation_mode,
              sample_mode = sample_mode,
              bandwidth = bandwidth,
              zero.rm = zero.rm,
              !!!dot_args
            )
          )
        }
        .x
      }
    ) %>%
    ungroup() %>%
    select(-matches("_ratio"))
}


#' Bootstrap doses
#' `r lifecycle::badge("deprecated")`
#'
#' @description
#' Compute bootstrapped doses based on the ratios in `doses_ratio` and the doses count in `ri_data` with respect to the pair of doses
#' in `sample_pair`.
#'
#' This function is deprecated and will be removed in a future version. Please use [impute_missing_doses()] instead.
#'
#'
#' @inheritParams commonParams
#' @inherit compute_doses_ratio
#' @param sample_mode `[character(1)]` The same as in [impute_missing_doses()] when `imputation_mode = "stochastic"`.
#' But here, only "uniform" is supported.
#'
#' @return A data frame containing the bootstrapped doses. The columns are the same as in `doses_ratio`.
#'
#' @seealso [compute_doses_ratio()], [impute_missing_doses()]
#'
#' @export
#'
boot_doses <- function(
  ri_data,
  doses_ratio,
  sample_pair,
  sample_mode = "uniform"
) {
  lifecycle::deprecate_warn(
    "0.0.0",
    "boot_doses()",
    "impute_missing_doses()",
    always = T
  )

  sample_mode <- match.arg(sample_mode, choices = c("uniform", "normal"))
  if (sample_mode != "uniform") {
    stop(
      "Currently, only 'uniform' sample_mode is supported in boot_doses(). Please use impute_missing_doses() instead."
    )
  }

  impute_missing_doses(
    ri_data,
    doses_ratio,
    sample_pair,
    imputation_mode = "stochastic",
    sample_mode = sample_mode,
    zero.rm = TRUE
  )
}


#' Compute bootstrap samples
#'
#' Calculate the ratios to be used for bootstrapping using the pair of doses in the `sample_pair` argument.
#'
#' @inheritParams commonParams
#'
#' @return A data frame containing the ratios for bootstrapping. The columns are the same as in `ri_data` with the addition
#'  of `live_births` column.
#'
#' @note
#'  By dose, we mean the identifier of each given dose for each vaccine which is the vaccine name and the dose number concatenated
#'  as described in the `ri_data` argument.
#'
#' @seealso [impute_missing_doses()]
#'
#' @export
#'
compute_doses_ratio <- function(ri_data, live_births, sample_pair = NULL, dose_names = NULL) {
  sample_pair <- sample_pair %||%
    get_default_sample_pair(dose_names = dose_names, ri_data = ri_data)

  ri_data %>%
    left_join(live_births, by = c("dist_code", "year")) %>%
    mutate(dplyr::across(
      tidyr::all_of(names(sample_pair)),
      ~ .x / get(sample_pair[[dplyr::cur_column()]])
    ))
}
