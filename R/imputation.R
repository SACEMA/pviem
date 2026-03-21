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

  dose_cols <- names(sample_pair)
  # Precompute all column references
  col_refs <- lapply(dose_cols, \(dose) {
    list(
      dose = dose,
      ratio = paste0("i.", dose),
      den = sample_pair[[dose]]
    )
  })

  out <- to_dt(ri_data)[to_dt(doses_ratio), on = pviem_env$col_map$id_cols]
  if (pviem_env$col_map$birth %in% names(ri_data) && pviem_env$col_map$birth %in% names(doses_ratio)) {
    # TODO: Need to be removed after the birth column is only included in ri_data
    data.table::set(out, j = paste0("i.", pviem_env$col_map$birth), value = NULL)
  }
  data.table::setorderv(out, pviem_env$col_map$time)
  out[,
    (dose_cols) := lapply(col_refs, \(ref) {
      sampler(
        r = get(ref$ratio),
        x = get(ref$dose),
        den = get(ref$den),
        imputation_mode = imputation_mode,
        sample_mode = sample_mode,
        bandwidth = bandwidth,
        zero.rm = zero.rm,
        ...
      )
    }),
    by = c(pviem_env$col_map$admin)
  ][, (sapply(col_refs, \(ref) ref$ratio, USE.NAMES = F)) := NULL][]
}

#' Compute bootstrap samples
#'
#' Calculate the ratios to be used for bootstrapping using the pair of doses in the `sample_pair` argument.
#'
#' @inheritParams commonParams
#'
#' @return A data frame containing the ratios for bootstrapping. The columns are the same as in `ri_data` with the addition
#'  of the `birth` column defined in [setup_pviem()].
#'
#' @note
#'  By dose, we mean the identifier of each given dose for each vaccine which is the vaccine name and the dose number concatenated
#'  as described in the `ri_data` argument.
#'
#' @seealso [impute_missing_doses()]
#'
#' @export
#'
compute_doses_ratio <- function(ri_data, live_births = lifecycle::deprecated(), sample_pair = NULL, dose_names = NULL) {
  sample_pair <- sample_pair %||%
    get_default_sample_pair(dose_names = dose_names, ri_data = ri_data)

  # dose_cols <- names(sample_pair)
  out <- to_dt(ri_data)
  if (lifecycle::is_present(live_births)) {
    lifecycle::deprecate_warn(
      when = "0.2.0",
      what = "compute_doses_ratio(live_births)",
      details = "Please include live births data in 'ri_data' instead."
    )
    if (pviem_env$col_map$birth %in% names(ri_data)) {
      rlang::inform(sprintf(
        "birth column ('%s') already exists in 'ri_data'. The live_births argument will be ignored.",
        pviem_env$col_map$birth
      ))
    } else {
      out <- out[to_dt(live_births), on = pviem_env$col_map$id_cols, nomatch = 0L]
    }
  } else if (!pviem_env$col_map$birth %in% names(ri_data)) {
    abort_bad_arg(
      arg = "birth column defined in setup_pviem()",
      must = "be present in 'ri_data' when 'live_births' argument is not provided"
    )
  }

  out <- out[,
    c(
      .SD,
      mapply(
        \(n, d) get(n) / get(d),
        names(sample_pair),
        unname(sample_pair),
        SIMPLIFY = FALSE
      )
    ),
    # TODO: Need to remove the birth column completely after it is only included in ri_data
    .SDcols = pviem_env$col_map$non_dose_cols
  ]
  data.table::setcolorder(out, pviem_env$col_map$birth, after = ncol(out))
  out
}
