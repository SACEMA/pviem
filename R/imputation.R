#' @title Missing doses imputation
#' @description Impute missing doses based on the observed doses in `ri_data` with respect to the target-reference
#' pairs defined in `sample_pair` argument. The imputation can be performed using different assumptions.
#'
#' @inheritParams commonParams
#'
#' @param ri_data `[data.frame]` Contains the routine immunization data as defined in [dummy_yearly_ri_data]
#' or [dummy_monthly_ri_data] (see **RI data section in details**).
#'
#' @param doses_ratio `[data.frame]` `r lifecycle::badge("deprecated")` This argument is deprecated as of version
#' 0.2.0 and will be removed in future versions. Ratios are now computed internally within this functions, so
#' there is no need to compute them separately.
#'
#' @param sample_pair `[list<character(1) = character(1)>]` Named list where each name is a dose (e.g. 'OPV1')
#' we would like to impute (we see as target) and the corresponding value is the reference (i.e. 'OPV0') we would
#' like to use as denominator (we see as reference) to compute the ratios (target/reference) during the missing
#' doses imputation. The reference may represent live births or any other dose. When `NULL`, the default value is
#' computed using the [get_default_sample_pair()].
#'
#' @param imputation_mode `['stochastic' | 'deterministic' | 'custom']` Indicates the imputation assumption to use
#' when imputing missing doses (see **Imputation assumptions section in details**).
#'
#' @param sample_mode `[character(1) | function(1)]` Indicates the sampling approach to use. The options
#' to choose from, depend on the `imputation_mode` value (see **Imputation assumptions section in details**).
#'
#' @param bandwidth `[numeric(1)]` Indicates the standard deviation of the Gaussian kernel to use when
#' `sample_mode = "gaussian"`. The value has to be chosen carefully. Too small values might lead to very localised
#' sampling and thus less accurate imputation, while too large values might lead to almost uniform sampling and thus
#' less accurate imputation as well. So chose a value that is large enough to allow sampling from a reasonable range
#' of years or months but not too large to be close to uniform sampling. The default value is 1.
#'
#' @param zero.rm `[logical(1)]` If TRUE (default), zeros are removed during the imputation of missing doses.
#'
#' @param .sampler_args `[list]` A list of additional arguments to pass to the custom sampling function when
#' `imputation_mode = "custom"`. This allows users to provide extra parameters required by their custom
#' sampling function without modifying the main function signature.
#'
#' @return `[data.frame]` `ri_data` with missing values filled.
#'
#' @details
#'
#' ## RI data structure
#'
#' The column names for administrative units, year, month (if applicable) and birth
#' cohort should match those defined in `admin`, `year`, `month` (if `monthly = TRUE` in [config_pviem()]) and `birth`
#' arguments in [config_pviem()] respectively. For instance, if `admin = c("province", "district")`, then `ri_data`
#' should contain two administrative unit columns named `province` and `district`. `year`, `month` and `birth` columns
#' should also be named according to the corresponding arguments in [config_pviem()]. In addition to these columns,
#' `ri_data` should contain columns for each vaccine dose following the naming convention defined in `vs_info`
#' (e.g., "OPV0", "IPV1", etc.). Each of these columns should contain the number of doses administered for that
#' vaccine dose in each admin unit-year (or admin unit-year-month if `monthly = TRUE`  in [config_pviem()]).
#'
#' This data is allowed to have missing values (NA) only for vaccine dose columns.
#'
#' ## Imputation assumptions
#'
#' The imputation can be performed using different assumptions defined in `imputation_mode` argument. The options are:
#'   * `'stochastic'` (default): Impute missing values using the bootstrapping approach. The `sample_mode` argument
#'   options for this imputation assumption are:
#'     - `'uniform'` (default for this imputation assumption): Assumes equal probability of sampling a missing value
#'     from any observed value across the time period for a given administrative unit and vaccine dose.
#'     - `'position'`: Assigns higher sampling probability to observed values that are temporally closer to the
#'     missing value. This approach assumes that the vaccination patterns are more similar in closer years or months.
#'     - `'gaussian'`: Similar to `'position'` but applies Gaussian-shaped weights with mean 0 and standard deviation
#'     equal to `bandwidth`, providing a smooth decay in probability as temporal distance increases.
#'
#'   * `'deterministic'`: Impute missing values using the mean, the median, the minimum or the maximum of the
#'   observed values. The `sample_mode` argument options for this imputation assumption are:
#'     - `'mean'` (default for this imputation mode): Impute missing values using the mean of all non-null ratios
#'     for each missing value.
#'     - `'min'`: Impute missing values using the minimum of all non-null ratios for each missing value.
#'     - `'max'`: Impute missing values using the maximum of all non-null ratios for each missing value.
#'
#'   * `'custom'`: Impute missing values using a custom function. In this case, the `sample_mode` argument should be a
#'   function with the format `fun(r, na_idx, notnull_idx, ...)` where:
#'     - `r`: is a numeric vector of ratios (computed based on `sample_pair`) of a specific vaccine dose in a specific
#'     administrative unit.
#'     - `na_idx`: is an integer vector of indices of missing values in `r`.
#'     - `notnull_idx`: is an integer vector of indices of non-missing and non-zero (if `zero.rm` is `TRUE`) values
#'     in `r`.
#'     - `...`: additional arguments passed to the function.
#'
#' @note
#' The imputation is not done directly on the dose counts but rather on the ratios between target-reference pairs
#' defined in `sample_pair` and the result is multiplied by the reference value to obtain the imputed dose count.
#'
#' @examples
#' \dontshow{
#' # Save the current configuration before this example changes it.
#' # config_pviem() changes the configuration for the whole R session, so an
#' # example must give the user back the configuration they had before it ran.
#' .old_config <- get_pviem_config()
#' }
#' # Map the administrative columns of the bundled datasets
#' config_pviem(admin = c("prov_code", "dist_code"))
#' ri_data <- dummy_yearly_ri_data
#' colSums(is.na(ri_data[c("OPV0", "OPV1", "IPV1", "IPV2")]))
#'
#' # Stochastic imputation (default): dose/live births ratios are resampled
#' # within each admin unit
#' imputed <- withr::with_seed(42, impute_missing_doses(ri_data))
#' head(imputed)
#' anyNA(imputed)
#'
#' # Give a higher sampling probability to ratios from nearby years
#' imputed <- withr::with_seed(42, {
#'   impute_missing_doses(ri_data, sample_mode = "gaussian", bandwidth = 2)
#' })
#'
#' # Deterministic imputation with the mean ratio
#' imputed <- impute_missing_doses(
#'   ri_data,
#'   imputation_mode = "deterministic",
#'   sample_mode = "mean"
#' )
#'
#' # Impute only the IPV doses
#' ipv_pair <- list(IPV1 = "live_births", IPV2 = "live_births")
#' imputed <- withr::with_seed(42, {
#'   impute_missing_doses(ri_data, sample_pair = ipv_pair)
#' })
#' colSums(is.na(imputed[, c("OPV0", "OPV1", "IPV1", "IPV2")]))
#'
#' # Custom imputation with the median ratio
#' # (the function is first checked on random inputs)
#' median_ratio <- function(r, na_idx, notnull_idx, ...) {
#'   stats::median(r[notnull_idx])
#' }
#' imputed <- withr::with_seed(42, {
#'   impute_missing_doses(
#'     ri_data,
#'     imputation_mode = "custom",
#'     sample_mode = median_ratio
#'   )
#' })
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
#' }
#'
#' @seealso [validate_ri_data()], [validate_sample_pair()], [get_default_sample_pair()], [shift_doses()],
#' [compute_immunity_samples()], [config_pviem()]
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
      arg = "birth column defined in config_pviem()",
      must = "be present in 'ri_data' as 'doses_ratio' is deprecated",
    )
  }

  imputation_mode <- match.arg(imputation_mode, choices = pviem_env$IMPUTATION_MODES)

  # Handle sample_mode validation based on imputation_mode
  if (imputation_mode == "custom") {
    abort_bad_arg_type(
      arg = sample_mode,
      classes = "function",
      arg_name = "For imputation_mode = 'custom', sample_mode",
      must_msg = "be provided as a function",
    )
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

#' @title Compute doses ratio for imputation
#' @description
#' `r lifecycle::badge("deprecated")`
#'
#' This function is deprecated as of version 0.2.0: [impute_missing_doses()]
#' now computes the ratios internally.
#'
#' Calculate the ratios to be used for missing dose imputation using the target-reference pairs
#' in the `sample_pair` argument.
#'
#' @inheritParams commonParams
#' @inheritParams commonParamsImpute
#'
#' @param dose_names `[character]` `r lifecycle::badge("deprecated")`. A character vector of dose column
#' names to compute the ratios for. This argument is deprecated as of version 0.2.0. Please provide the `sample_pair`
#' argument or ensure that `ri_data` is validated to have the appropriate dose columns.
#'
#' @return `[data.frame]` The ratios for each dose specified in `sample_pair` names. The columns are the same as in
#' `ri_data` with the addition of the `birth` column defined in [config_pviem()].
#'
#' @note
#' By dose, we mean the identifier of each given dose for each vaccine which is the vaccine name and
#' the dose number concatenated as described in the `ri_data` argument.
#'
#' @examples
#' \dontshow{
#' # Save the current configuration before this example changes it.
#' # config_pviem() changes the configuration for the whole R session, so an
#' # example must give the user back the configuration they had before it ran.
#' .old_config <- get_pviem_config()
#' }
#' # Map the administrative columns of the bundled datasets
#' config_pviem(admin = c("prov_code", "dist_code"))
#'
#' # Deprecated: impute_missing_doses() now computes the ratios internally
#' ratios <- compute_doses_ratio(dummy_yearly_ri_data)
#' head(ratios)
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
#' }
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
      arg = "birth column defined in config_pviem()",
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
}
