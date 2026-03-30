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
  ..., # FIXME Not backward compatible (Was at the end of the arguments list)
  doses_ratio = deprecated(),
  sample_pair = NULL,
  imputation_mode = NULL,
  sample_mode = NULL,
  bandwidth = 1.0,
  zero.rm = TRUE,
  .sampler_args = rlang::list2() # NEW
) {
  # Make sure that no unused arguments are passed in ...
  abort_unused_args()
  .copy <- TRUE
  if (lifecycle::is_present(doses_ratio)) {
    lifecycle::deprecate_warn(
      when = "0.2.0",
      what = "impute_missing_doses(doses_ratio)", # What is deprecated
      details = sprintf(
        "Please combine birth data with column name '%s' to 'ri_data'.",
        pviem_env$col_map$birth
      ) # Guidance
    )
    if (!pviem_env$col_map$birth %in% names(ri_data)) {
      if (pviem_env$col_map$birth %in% names(doses_ratio)) {
        ri_data <- to_dt(ri_data)[
          to_dt(doses_ratio)[, pviem_env$col_map$non_dose_cols, with = FALSE],
          on = pviem_env$col_map$id_cols,
          nomatch = 0L
        ]
        copy <- FALSE
      }
    }
  }
  if (!pviem_env$col_map$birth %in% names(ri_data)) {
    abort_bad_arg(
      arg = "birth column defined in setup_pviem()",
      must = "be present in 'ri_data' as 'doses_ratio' is deprecated",
    )
  }

  imputation_mode <- match.arg(imputation_mode, choices = pviem_env$IMPUTATION_MODES)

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
    sample_mode <- match.arg(sample_mode, choices = pviem_env$SAMPLE_MODES[[imputation_mode]])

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
  if (!length(sample_pair)) {
    return(to_dt(ri_data))
  }

  dose_cols <- names(sample_pair)

  # out <- to_dt(ri_data)[to_dt(doses_ratio), on = pviem_env$col_map$id_cols]
  # # if (pviem_env$col_map$birth %in% names(ri_data) && pviem_env$col_map$birth %in% names(doses_ratio)) {
  # #   # TODO Need to be removed after the birth column is only included in ri_data
  # #   data.table::set(out, j = paste0("i.", pviem_env$col_map$birth), value = NULL)
  # # }
  out <- to_dt(ri_data, copy = .copy)
  data.table::setorderv(out, pviem_env$col_map$time)
  out[,
    (dose_cols) := lapply(dose_cols, \(targ) {
      sampler(
        target = .SD[[targ]],
        reference = .SD[[sample_pair[[targ]]]],
        imputation_mode = imputation_mode,
        sample_mode = sample_mode,
        bandwidth = bandwidth,
        zero.rm = zero.rm,
        .sampler_args
      )
    }),
    by = c(pviem_env$col_map$admin)
  ] #[, (sapply(col_refs, \(ref) ref$ratio, USE.NAMES = F)) := NULL][]
  out
}

#' Compute bootstrap samples
#'
#' Calculate the ratios to be used for bootstrapping using the pair of doses in the `sample_pair` argument.
#'
#' @inheritParams commonParams
#' @param dose_names `[character]` `r lifecycle::badge("deprecated")`. A character vector of dose column
#' names to compute the ratios for. This argument is deprecated. Please provide the `sample_pair` argument
#' or ensure that `ri_data` is validated to have the appropriate dose columns.
#'
#' @return A data frame containing the ratios for bootstrapping. The columns are the same as in `ri_data`
#' with the addition of the `birth` column defined in [setup_pviem()].
#'
#' @note
#'  By dose, we mean the identifier of each given dose for each vaccine which is the vaccine name and
#' the dose number concatenated as described in the `ri_data` argument.
#'
#' @seealso [impute_missing_doses()]
#'
#' @export
#'
compute_doses_ratio <- function(
  ri_data,
  live_births = deprecated(),
  ...,
  sample_pair = NULL,
  dose_names = deprecated()
) {
  lifecycle::deprecate_warn(
    when = "0.2.0",
    what = "compute_doses_ratio()",
    details = paste(
      "This function will be removed in the next major release. Please use directly",
      "'impute_missing_doses()' instead as it now computes the ratios internally."
    )
  )
  if (...length() > 0) {
    lifecycle::deprecate_warn(
      when = "0.2.0",
      what = "compute_doses_ratio(sample_pair = 'is not a positional argument anymore')",
      details = "Please provide it as a named argument."
    )
    sample_pair <- ..1
    dose_names <- if (...length() > 1) ..2 else deprecated()
  }
  if (lifecycle::is_present(dose_names)) {
    lifecycle::deprecate_warn(
      when = "0.2.0",
      what = "compute_doses_ratio(dose_names)", # What is deprecated
      details = "Please provide 'sample_pair' argument or ensure that 'ri_data' is validated." # Guidance
    )
    sample_pair <- sample_pair %||% get_default_sample_pair(ri_data = ri_data, dose_names = dose_names)
  } else {
    sample_pair <- sample_pair %||% get_default_sample_pair(ri_data = ri_data)
  }

  # dose_cols <- names(sample_pair)
  id_cols <- pviem_env$col_map$id_cols
  birth_col <- pviem_env$col_map$birth
  out <- to_dt(ri_data)
  if (lifecycle::is_present(live_births)) {
    lifecycle::deprecate_warn(
      when = "0.2.0",
      what = "compute_doses_ratio(live_births)",
      details = "Please include live births data in 'ri_data' instead."
    )
    if (birth_col %in% names(ri_data)) {
      rlang::inform(sprintf(
        "birth column ('%s') already exists in 'ri_data'. The 'live_births' argument will be ignored.",
        birth_col
      ))
    } else {
      out <- out[to_dt(live_births), on = pviem_env$col_map$id_cols, nomatch = 0L]
      id_cols <- pviem_env$col_map$non_dose_cols
    }
  } else if (!birth_col %in% names(ri_data)) {
    abort_bad_arg(
      arg = "birth column defined in setup_pviem()",
      must = "be present in 'ri_data' when 'live_births' argument is not provided"
    )
  }

  out[,
    c(
      .SD,
      Map(
        \(targ, ref) out[[targ]] / out[[ref]],
        names(sample_pair),
        sample_pair
      )
    ),
    # TODO To be replaced by idcols when birth column completely after it is only included in ri_data
    # .SDcols = pviem_env$col_map$id_cols
    .SDcols = id_cols
  ]
  # # TODO To be removed when birth column completely after it is only included in ri_data
  # data.table::setcolorder(out, birth_col, after = ncol(out))
  # out
}
