#' Missing doses imputation
#'
#' Impute missing doses based on the ratios in `doses_ratio` and the doses count in `doses_data` with respect to the pair of doses
#' in `sample_pair`.
#'
#' @inheritParams commonParams
#' @inherit compute_doses_ratio
#'
#' @return A data frame containing the `doses_data` with missing values filled.
#'
#' @export
#'
impute_missing_doses <- function(
  doses_data,
  doses_ratio,
  sample_pair = NULL,
  imputation_mode = NULL,
  sample_mode = NULL,
  bandwidth = 1.0,
  zero.rm = TRUE,
  ...
) {
  imputation_mode <- match.arg(
    imputation_mode,
    choices = imputation_mode_options
  )
  # Handle sample_mode validation based on imputation_mode
  if (imputation_mode == "custom") {
    if (is.null(sample_mode)) {
      stop(
        "For 'custom' imputation_mode, sample_mode must be provided as a function"
      )
    }
    if (!is.function(sample_mode)) {
      stop("For 'custom' imputation_mode, sample_mode must be a function")
    }
  } else {
    sample_mode <- match.arg(
      sample_mode,
      choices = sample_mode_options[[imputation_mode]]
    )
  }
  # Handle bandwidth validation for Gaussian sampling
  if (sample_mode == "gaussian") {
    if (bandwidth <= 0) {
      stop("bandwidth should be a positive value")
    } else if (bandwidth < .5) {
      warning(
        "bandwidth < 0.5 might be too small for gaussian sampling. The sampling might be very localised."
      )
    }
  }
  sample_pair <- sample_pair %||% get_default_sample_pair(doses_data = doses_data)

  doses_data %>%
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
          .x[[dose]] <- sampler(
            r = .x[[stringr::str_c(dose, "_ratio")]],
            x = .x[[dose]],
            den = .x[[sample_pair[[dose]]]],
            imputation_mode = imputation_mode,
            sample_mode = sample_mode,
            bandwidth = bandwidth,
            zero.rm = zero.rm,
            ...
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
#' Compute bootstrapped doses based on the ratios in `doses_ratio` and the doses count in `doses_data` with respect to the pair of doses
#' in `sample_pair`.
#'
#' This function is deprecated and will be removed in a future version. Please use [impute_missing_doses()] instead.
#'
#'
#' @inheritParams commonParams
#' @inherit compute_doses_ratio
#' @param sample_mode The same as in [impute_missing_doses()] when `imputation_mode = "stochastic"`.
#' But here, only "uniform" is supported.
#'
#' @return A data frame containing the bootstrapped doses. The columns are the same as in `doses_ratio`.
#'
#' @seealso [compute_doses_ratio()]
#'
#' @export
#'
boot_doses <- function(
  doses_data,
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
    doses_data,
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
#' @return A data frame containing the ratios for bootstrapping. The columns are the same as in `doses_data` with the addition
#'  of `live_births` column.
#'
#' @note
#'  By dose, we mean the identifier of each given dose for each vaccine which is the vaccine name and the dose number concatenated
#'  as described in the `doses_data` argument.
#'
#' @export
#'
compute_doses_ratio <- function(doses_data, live_births, sample_pair = NULL, dose_names = NULL) {
  sample_pair <- sample_pair %||%
    get_default_sample_pair(dose_names = dose_names, doses_data = doses_data)

  doses_data %>%
    left_join(live_births, by = c("dist_code", "year")) %>%
    mutate(dplyr::across(
      tidyr::all_of(names(sample_pair)),
      ~ .x / get(sample_pair[[dplyr::cur_column()]])
    ))
}
