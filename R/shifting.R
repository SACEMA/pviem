#' Shift doses to match birth cohort
#'
#' @description
#' * `shift_doses()`: Shift doses based on the vaccination schedule to match the birth cohort.
#' * `compute_shift_prop()`: Calculate shift proportions based on the vaccination schedule and the
#' birth distribution to accommodate the birth cohort.
#'
#' @inheritParams commonParams
#'
#' @return
#' * `shift_doses()[data.frame]`: A data frame containing the shifted doses. The columns are the same
#' as the input `ri_data`.
#' * `compute_shift_prop()[data.frame]`: A data frame containing the shift proportions for each vaccine
#' and dose in each administrative unit. The columns are:
#'     * Admin columns or month column: All administrative columns as defined in `admin` in [setup_pviem()]
#'       if `monthly` is set to `FALSE` else month column as defined in `month` in [setup_pviem()].
#'     * `vaccine`: Type character representing the vaccine name.
#'     * `dose`: Type character representing for each vaccine, the dose identifier (e.g., "OPV1", "IPV2").
#'     * `prop`: Type numeric representing the proportion of the dose to be shifted to accommodate the birth cohort.
#'
#' @details
#' The `shift_doses()` function shifts doses to match the birth cohort based on the vaccination schedule.
#' The shift is performed according to the specified `shift_mode` which can be either "full" or "partial".
#'
#' When `monthly` is set to `TRUE` in [setup_pviem()], `compute_shift_prop()` calculates the shift proportions
#' for each month-dose-vaccine combination by converting the age at which the dose is given in month. So the
#' size of the output will be 12 (months) * number of doses * number of vaccines.
#'
#' When `monthly` is set to `FALSE`, it calculates the shift proportions for each admin-dose-vaccine combination
#' by converting the age at which the dose is given in year. So the size of the output will be number of admin
#' units * number of doses * number of vaccines. if `birth_seasonality` is also provided, it is used to adjust
#' the calculation, othewise, the birth is assumed to be uniformly distributed across the 12 months of a year
#' for all admin units.
#'
#' @note
#' The shift proportion refers to the proportion of the dose to be shifted to accommodate the birth cohort.
#' For instance, if a dose is given at 6 months of age, the shift proportion when the data is yearly
#' (`monthly = FALSE`) will be 0.5 (6 months / 12 months) if we assume a uniform birth distribution
#' (`birth_seasonality = NULL`). That means half of the children who have received that dose in a specific year
#' are more likely to be born in the previous year. That's why this half of the doses is shifted to the previous year.
#'
#' @note
#' Ideally, `ri_data` should be the output of [impute_missing_doses()]. However, if there is no
#' missing value, it is unnecessary but make sure it contains birth column as specified in [setup_pviem()].
#'
#' @seealso [impute_missing_doses()], [handle_extra_doses()], [compute_immunity_sample()], [validate_ri_data()]
#'
#' @export
#'
shift_doses <- function(
  ri_data,
  shift_prop = NULL,
  shift_mode = "full",
  vs_info = NULL,
  birth_seasonality = NULL
) {
  shift_mode <- match.arg(shift_mode, choices = pviem_env$SHIFT_MODES)

  # dose_cols <- names(ri_data) %//% pviem_env$col_map$non_dose_cols
  if (rlang::is_empty(shift_prop) && rlang::is_empty(vs_info)) {
    abort_bad_arg(arg = "either 'shift_prop' or 'vs_info'", must = "be provided")
  }
  if (rlang::is_empty(shift_prop)) {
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
    doses := round(shift_dose(doses, prop, shift_mode = shift_mode)),
    by = c(pviem_env$col_map$admin, "vaccine", "dose")
  ][, dcast(
    .SD,
    stats::as.formula(paste(paste(pviem_env$col_map$non_dose_cols, collapse = "+"), "~ dose")),
    value.var = "doses"
  )]
  data.table::setcolorder(out, pviem_env$col_map$birth, after = ncol(out))
  out
}


#' @inheritParams commonParams
#' @rdname shift_doses
#' @param dist_codes `[character]` `r lifecycle::badge("deprecated")` Optional character vector of district codes.
#' This argument is deprecated. Please use the `admin_info` argument instead.
#' @param admin_info `[data.frame]` Optional data frame containing the administrative information of the districts.
#' It can be any data containing the administrative information of the districts (e.g., `ri_data`, `live_births`
#' or `birth_seasonality`). Required when `birth_seasonality` is not provided and `monthly` is set to `FALSE` in
#' [setup_pviem()].
#'
#' @export
#'
compute_shift_prop <- function(
  vs_info,
  dist_codes = deprecated(),
  admin_info = NULL,
  birth_seasonality = NULL
) {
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
        arg = "'admin' defined in setup_pviem()",
        must = sprintf(
          "have only one column name when using 'dist_codes' argument to match the previous behavior; not %d.",
          length(pviem_env$col_map$admin)
        )
      )
    }
    admin_info <- data.table::data.table(dist_codes)
    names(admin_info) <- pviem_env$col_map$admin
  }
  if (is.null(admin_info) && is.null(birth_seasonality)) {
    abort_bad_arg(
      arg = "either 'admin_info' or 'birth_seasonality'",
      must = "be provided"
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


#' Shift doses to match birth cohort
#'
#' Shift doses to match birth cohort based on the vaccination schedule
#'
#' @inheritParams commonParams
#' @param doses `[numeric]` A vector of doses of a specific vaccine given to babies in a given district. Each element
#' corresponds to a specific year. The values are assumed to be in the ascending order of the year.
#' @param prop `[numeric]` A vector of dose proportions to shift. It corresponds to `prop` column of the return data
#' of [compute_shift_prop()].
#'
#' @return A vector of shifted doses.
#'
#' @keywords internal
#'
shift_dose <- function(doses, prop, shift_mode = 'full') {
  if (!shift_mode %in% pviem_env$SHIFT_MODES) {
    rlang::abort(
      sprintf(
        "Invalid shift mode: '%s'. Valid options are: '%s'.",
        shift_mode,
        paste(pviem_env$SHIFT_MODES, collapse = "', '")
      ),
      class = "pviem_invalid_shift_mode"
    )
  }

  n <- length(doses)
  res <- numeric(n)
  p = prop[1]
  z <- floor(p)
  r <- p - z

  if (z >= n) {
    rlang::abort(
      sprintf("The shift proportion is too large (%.2f) for the number of time (%d).", p, n),
      class = "pviem_shift_prop_too_large"
    )
  }

  res[1:(n - z)] <- doses[(z + 1):n]
  if (shift_mode == 'full' && r > 0) {
    res <- res * (1 - r) + c(res[-1], 0) * r
  }
  res
}
