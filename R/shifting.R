#' @title Shift doses to match birth cohort
#' @description
#' * `shift_doses()`: Shift doses based on the vaccination schedule to match the birth cohort.
#' * `compute_shift_prop()`: Calculate shift proportions based on the vaccination schedule and the
#' birth distribution to accommodate the birth cohort.
#'
#' @inheritParams commonParamsImpute
#' @inheritParams commonParams
#'
#' @param shift_prop `[data.frame]` Contains the shift proportions for each vaccine dose in each
#' administrative unit, computed using [compute_shift_prop()].
#'
#' @param shift_mode `['full' | 'partial']` Indicates the dose shifting assumption (see Shifting
#' assumptions section in details).
#'
#' @param birth_seasonality `[data.frame]` Contains the birth distribution across the 12 months
#' of a year for each administrative unit as defined in [dummy_birth_seasonality]. If `NULL`, a
#' uniform distribution is assumed, meaning that the live births are evenly distributed across
#' the 12 months.
#'
#'
#' @return
#' * `shift_doses()` `[data.table]`: The shifted doses with the same structure as `ri_data`.
#' * `compute_shift_prop()` `[data.table]`: The shift proportions for each vaccine and dose in each
#' administrative unit (see Shift proportion calculation section in details).
#'
#' @details
#'
#' ## Shifting assumptions
#'
#' The `shift_doses()` function shifts doses to match the birth cohort based on the vaccination
#' schedule. The shift is performed according to the specified `shift_mode` which can be either:
#'   * `'full'` (default): Shift doses using the full proportion. This means that if the proportion
#'   is 0.5, half of the doses at a given time point (year or month) will be shifted to the previous
#'   time point. However, if the proportion is 1.25, the number of doses at a given time point will
#'   be moved to the previous time point and the same rule from the previous example applies to the
#'   remaining fraction (0.25) from the new time point.
#'   * `'partial'`: Shift doses using the integer part of the proportion. This means that if the
#'   proportion is 0.5, nothing happens. On the other hand, if the proportion is 1.25, the number of
#'   doses at a given time point will be moved to the previous time point. So the difference with the
#'   "full" mode is that nothing/everything is shifted.
#'
#' ## Shift proportion calculation
#'
#' When `monthly = TRUE` in [config_pviem()], `compute_shift_prop()` calculates the shift proportions
#' for each month-dose-vaccine combination by converting the age at which the dose is given in month.
#' So the size of the output will be 12 (months) * number of doses * number of vaccines. The output
#' format is:
#'   * month column: As defined `month` argument in [config_pviem()].
#'   * `vaccine`, `dose`: as in `vs_info`.
#'   * `prop`: Type numeric representing the proportion of the dose to be shifted to accommodate
#'   the birth cohort.
#'
#' When `monthly = FALSE`, it calculates the shift proportions for each admin-dose-vaccine combination
#' by converting the age at which the dose is given in year. So the size of the output will be number
#' of admin units * number of doses * number of vaccines. if `birth_seasonality` is also provided, it
#' is used to adjust the calculation; otherwise, births are assumed to be uniformly distributed across
#' the 12 months of a year for all admin units. The output format is:
#'   * admin columns: All administrative columns as defined in `admin` in [config_pviem()].
#'   * `vaccine`, `dose`, `prop`: as in the previous output format.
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
#' imputed <- withr::with_seed(42, impute_missing_doses(dummy_yearly_ri_data))
#'
#' # Proportion of each dose to shift to the previous year, by admin unit
#' shift_prop <- compute_shift_prop(
#'   prep_dummy_vs_info,
#'   birth_seasonality = dummy_birth_seasonality
#' )
#' head(shift_prop)
#'
#' # Without birth seasonality, births are assumed to be uniform across the year
#' head(compute_shift_prop(prep_dummy_vs_info, admin_info = imputed))
#'
#' # Shift doses with precomputed proportions ...
#' shifted <- shift_doses(imputed, shift_prop = shift_prop)
#' head(shifted)
#'
#' # ... or let shift_doses() compute them, shifting only the whole part of
#' # each proportion (a proportion of 0.5 shifts nothing)
#' shifted <- shift_doses(
#'   imputed,
#'   vs_info = prep_dummy_vs_info,
#'   birth_seasonality = dummy_birth_seasonality,
#'   shift_mode = "partial"
#' )
#' head(shifted)
#'
#' # For monthly data, proportions only depend on the month
#' config_pviem(admin = c("prov_code", "dist_code"), monthly = TRUE)
#' head(compute_shift_prop(prep_dummy_vs_info))
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
#' }
#'
#' @seealso [impute_missing_doses()], [handle_extra_doses()], [compute_immunity_samples()],
#' [validate_ri_data()], [validate_vs_info()], [validate_birth_seasonality()], [config_pviem()]
#'
#' @export
#'
shift_doses <- function(
  ri_data,
  ...,
  shift_prop = NULL,
  shift_mode = "full",
  vs_info = NULL,
  birth_seasonality = NULL
) {
  abort_unused_args()

  shift_mode <- rlang::arg_match0(shift_mode, values = pviem_env$SHIFT_MODES)

  # dose_cols <- names(ri_data) %//% pviem_env$col_map$non_dose_cols
  if (rlang::is_empty(shift_prop)) {
    if (rlang::is_empty(vs_info)) {
      abort_bad_arg(arg = "'vs_info'", must = "be provided when 'shift_prop' is not, to compute the shift proportions.")
    }
    shift_prop <- compute_shift_prop(vs_info, admin_info = ri_data, birth_seasonality = birth_seasonality)
  } else {
    shift_prop <- to_dt(shift_prop)
  }

  merge_cols <- if (pviem_env$col_map$monthly) {
    pviem_env$col_map$month
  } else {
    pviem_env$col_map$admin
  } #! This because of shift_prop

  out <- melt(
    to_dt(ri_data),
    id.vars = pviem_env$col_map$non_dose_cols,
    variable.name = "dose",
    value.name = "doses"
  )[
    shift_prop,
    on = c(merge_cols, "dose"), # need to be changed
    nomatch = 0L
  ]
  data.table::setorderv(out, pviem_env$col_map$time)
  out <- out[,
    doses := round(shift_dose(
      doses,
      prop,
      shift_mode = shift_mode,
      dose = dose[1],
      admin = .BY[1:length(pviem_env$col_map$admin)]
    )),
    by = c(pviem_env$col_map$admin, "vaccine", "dose")
  ][, dcast(
    .SD,
    stats::as.formula(paste(paste(pviem_env$col_map$non_dose_cols, collapse = "+"), "~ dose")),
    value.var = "doses"
  )]
  data.table::setcolorder(out, pviem_env$col_map$birth, after = ncol(out))
  out
}


#' @rdname shift_doses
#'
#' @param dist_codes `[character]` `r lifecycle::badge("deprecated")` Optional character vector of administrative
#' unit codes. This argument is deprecated as of version 0.2.0 and will be removed in a future version.
#' Use the `admin_info` argument instead.
#'
#' @param admin_info `[data.frame]` Optional data frame containing the administrative unit column(s) defined by `admin`
#' argument in [config_pviem()]. It can be any data containing those columns (e.g., `ri_data` or `birth_seasonality`).
#' Required when `birth_seasonality` is not provided and `monthly = FALSE` (meaning yearly data) in [config_pviem()].
#'
#' @export
#'
compute_shift_prop <- function(
  vs_info,
  dist_codes = deprecated(),
  ...,
  admin_info = NULL,
  birth_seasonality = NULL
) {
  abort_unused_args()

  if (
    lifecycle::is_present(dist_codes) &&
      !pviem_env$col_map$monthly &&
      rlang::is_empty(admin_info) &&
      rlang::is_empty(birth_seasonality)
  ) {
    lifecycle::deprecate_warn(
      when = "0.2.0", # The version the argument was deprecated
      what = "compute_shift_prop(dist_codes)", # What is deprecated
      details = "Please use the `admin_info` argument instead." # Guidance
    )
    if (length(pviem_env$col_map$admin) > 1) {
      abort_bad_arg(
        arg = "'admin' defined in config_pviem()",
        must = sprintf(
          "have only one column name when using 'dist_codes' argument to match the previous behavior; not %d.",
          length(pviem_env$col_map$admin)
        )
      )
    }
    admin_info <- data.table::data.table(dist_codes)
    names(admin_info) <- pviem_env$col_map$admin
  }
  if (!pviem_env$col_map$monthly && rlang::is_empty(admin_info) && rlang::is_empty(birth_seasonality)) {
    abort_bad_arg(
      arg = "either 'admin_info' or 'birth_seasonality'",
      must = "be provided when 'monthly = FALSE' in config_pviem() setup"
    )
  }

  common_cols <- c("vaccine", "dose", "prop")
  if (pviem_env$col_map$monthly) {
    # month col + common cols
    data.table::data.table(month = 1:12)[,
      to_dt(vs_info, copy = TRUE)[, age := age * pviem_env$col_map$time_step],
      by = "month"
    ][,
      data.table::setnames(.SD, c("month", "age"), c(pviem_env$col_map$month, "prop"))
    ][, c(pviem_env$col_map$month, common_cols), with = FALSE]
  } else if (is.null(birth_seasonality)) {
    # admin cols + common cols
    to_dt(admin_info)[, (vs_info), by = c(pviem_env$col_map$admin)][,
      data.table::setnames(.SD, "age", "prop")
    ][, c(pviem_env$col_map$admin, common_cols), with = FALSE]
  } else {
    # admin cols + common cols
    ny <- floor(vs_info$age) # Number of complete years
    rym <- (vs_info$age - ny) * 12 # Remaining year in months to shift
    nm <- floor(rym) # Number of complete months to shift
    rm <- rym - nm # Remaining fraction of month to shift
    idx <- which(nm > 0)

    birth_seasonality <- to_dt(birth_seasonality, copy = TRUE) # copy because of setorderv
    # Order by month in descending order to calculate suffix sums correctly
    data.table::setorderv(birth_seasonality, pviem_env$col_map$month, order = -1L)
    birth_seasonality[,
      {
        b_norm <- .SD[[pviem_env$col_map$birth]] / sum(.SD[[pviem_env$col_map$birth]])
        # Pre-calculate suffix sums for all 12 months at once
        suffix_sums <- c(cumsum(b_norm[-.N]), 0)
        # Calculate the remaining fraction of the year to shift
        ry <- b_norm[nm + 1] * rm
        ry[idx] <- ry[idx] + suffix_sums[nm[idx]]

        c(vs_info[, c("vaccine", "dose")], list(prop = ny + ry))
      },
      .SDcols = pviem_env$col_map$birth,
      by = c(pviem_env$col_map$admin)
    ][, c(pviem_env$col_map$admin, common_cols), with = FALSE]
  }
  # shift_props[, c(match_col, "vaccine", "dose", "prop"), with = FALSE]
}


#' @title Shift doses to match birth cohort
#' @description Shift doses to match birth cohort based on the vaccination schedule
#'
#' @inheritParams commonParamsShift
#' @inheritParams commonParams
#'
#' @param doses `[numeric]` A vector of doses of a specific vaccine given to babies in a given
#' administrative unit. Each element corresponds to a specific time point. The values are assumed to be in
#' the ascending order of the time.
#'
#' @param prop `[numeric]` A vector of dose proportions to shift. It corresponds to `prop` column of the
#' output of [compute_shift_prop()].
#'
#' @param dose `[character(1)]` The name of the dose being shifted. This is used for informative warning
#' messages when the shift proportion is too large relative to the number of time points.
#'
#' @param admin `[character]` The name of the administrative unit corresponding to the doses being
#' shifted. This is used for informative warning messages when the shift proportion is too large relative
#' to the number of time points.
#'
#' @return `[numeric]` The shifted doses.
#'
#' @keywords internal
#'
shift_dose <- function(doses, prop, ..., shift_mode = 'full', dose = NULL, admin = NULL) {
  # shift_mode <- rlang::arg_match0(shift_mode, values = pviem_env$SHIFT_MODES)

  n <- length(doses)
  res <- numeric(n)
  p = prop[1] # prop is the same for all time points, so we can take the first element
  z <- as.integer(p)
  r <- p - z

  if (z >= n) {
    .step <- if (pviem_env$col_map$monthly) "month(s)" else "year(s)"
    dose <- if (is.null(dose)) "dose" else sprintf("'%s' dose", dose)
    admin_msg <- if (!is.null(admin)) sprintf(" for the admin unit '%s'", paste0(admin, collapse = "->")) else ""
    msg <- c(
      sprintf("Insufficient time points to shift %s counts%s.", dose, admin_msg),
      x = sprintf(
        "The number of time points (%d) should be greater than the number of full %s to shift (%d).",
        n,
        .step,
        z
      ),
      i = sprintf("Therefore, all %s counts will be zero for all time points.", dose),
      i = sprintf(
        "This is likely due to a large age (in %s) at which the %s is given in the vaccination schedule and/or a small time range.",
        .step,
        dose
      ),
      i = sprintf(
        "Please (i) ensure that all your data have been validated and (ii) check the vaccination schedule and the time range%s.",
        if (nchar(admin_msg)) admin_msg else " for all the admin units in your data"
      )
    )
    rlang::warn(msg, class = "pviem_shift_prop_too_large")
  } else {
    res[1:(n - z)] <- doses[(z + 1):n]
    if (shift_mode == 'full' && r > 0) {
      res <- res * (1 - r) + c(res[-1], 0) * r
    }
  }
  res
}
