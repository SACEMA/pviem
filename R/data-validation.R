#' Validate data required by the package
#'
#' @description
#' - `validate_all_data()`: Validate all data required by the package at once, and check that they are
#'   consistent with each other (e.g. the dose columns of `ri_data` must be doses of `vs_info`, and
#'   `sample_pair` must use columns of `ri_data`). It expects the vaccination schedule and efficacy
#'   tables preprocessed with [preprocess_vs_info()] and [preprocess_efficacy()].
#'
#' @param vs_info `[data.frame]` The vaccination schedule table. `validate_all_data()` and
#'   `validate_ri_data()` expect it preprocessed with [preprocess_vs_info()] (as [prep_dummy_vs_info]).
#'   `validate_vs_info()` expects the raw table (as [dummy_vs_info]) unless `preprocessed = TRUE`.
#'   `validate_efficacy()` and `validate_vax_imm_type()` accept either.
#' @param preprocessed `[logical(1)]` Whether the table being validated (`vs_info` for
#'   `validate_vs_info()`, `efficacy` for `validate_efficacy()`) is preprocessed. Default `FALSE` (raw).
#'
#' @inheritParams commonParams
#' @inheritParams commonParamsImpute
#' @inheritParams commonParamsShift
#' @inheritParams commonParamsHED
#' @inheritParams commonParamsComputeImmunity
#' @inherit handlerParams
#'
#' @return `[logical(1)]` Throws an error if the validation fails, with descriptive messages or
#' returns invisibly `TRUE`.
#'
#' @details
#'
#' # Validation rules
#'
#' ## General rules
#' - All data frames must be of class `data.frame` (or a subclass like `data.table`) and not be empty.
#' - All required columns must be present and no additional columns are allowed.
#' - Columns must have the correct names and data types as specified in the respective data specifications.
#' - No duplicated rows are allowed.
#'
#' Beyond these general rules, there are specific validation checks for each type of data frame.
#' We break them down by data type in the sections below.
#'
#' @examples
#' \dontshow{
#' # Save the current configuration before this example changes it.
#' # config_pviem() changes the configuration for the whole R session, so an
#' # example must give the user back the configuration they had before it ran.
#' .old_config <- get_pviem_config()
#' }
#' # Datasets without administrative columns do not depend on the configuration
#' # (each validator returns `TRUE` invisibly or throws an error)
#' validate_vs_info(dummy_vs_info)
#' validate_vs_info(prep_dummy_vs_info, preprocessed = TRUE)
#' validate_efficacy(efficacy_default, dummy_vs_info)
#' vax_imm_type <- list(OPV = c("mucosal", "humoral"), IPV = "humoral")
#' validate_vax_imm_type(vax_imm_type, prep_dummy_vs_info)
#'
#' # Map the administrative columns of the bundled datasets
#' config_pviem(admin = c("prov_code", "dist_code"))
#' validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info)
#' validate_birth_seasonality(dummy_birth_seasonality)
#' validate_sample_pair(list(IPV2 = "live_births"), dummy_yearly_ri_data)
#'
#' # Validate all the inputs at once
#' validate_all_data(
#'   vs_info = prep_dummy_vs_info,
#'   efficacy = prep_dummy_efficacy,
#'   ri_data = dummy_yearly_ri_data,
#'   birth_seasonality = dummy_birth_seasonality,
#'   sample_pair = get_default_sample_pair(dummy_yearly_ri_data),
#'   vax_imm_type = vax_imm_type
#' )
#'
#' # Invalid inputs raise informative errors
#' ri_data <- dummy_yearly_ri_data
#' ri_data$OPV3 <- ri_data$OPV1 # OPV3 is not in the vaccination schedule
#' try(validate_ri_data(ri_data, prep_dummy_vs_info))
#' try(validate_sample_pair(list(IPV2 = "BCG1"), dummy_yearly_ri_data))
#'
#' # With a single administrative column, 'prov_code' becomes an unknown column
#' config_pviem(admin = "dist_code")
#' try(validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info))
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
#' }
#'
#' @export
#'
validate_all_data <- function(
  vs_info,
  efficacy,
  ri_data,
  live_births = deprecated(),
  ...,
  birth_seasonality = NULL,
  sample_pair = NULL,
  vax_imm_type = NULL
) {
  abort_unused_args()

  validate_vs_info(vs_info, preprocessed = TRUE)
  validate_efficacy(efficacy, vs_info, preprocessed = TRUE)
  validate_ri_data(ri_data, vs_info)
  # TODO: Remove everything related to live_births after it is removed and birth column is only included in ri_data
  if (lifecycle::is_present(live_births)) {
    validate_live_births(live_births)
  }
  if (!is.null(birth_seasonality)) {
    validate_birth_seasonality(birth_seasonality)
  }
  if (!is.null(sample_pair)) {
    validate_sample_pair(sample_pair, ri_data)
  }
  if (!is.null(vax_imm_type)) {
    validate_vax_imm_type(vax_imm_type, vs_info)
  }

  #! Convert ri_data and live_births to data.table if not already
  ri_data <- to_dt(ri_data)
  # Admin units consistency checks
  n_ri_lb <- if (lifecycle::is_present(live_births) && !pviem_env$col_map$birth %in% names(ri_data)) {
    nrow(to_dt(live_births)[
      ri_data,
      on = pviem_env$col_map$id_cols,
      nomatch = 0L
    ])
  } else {
    Inf
  }
  # Get admin id for ri_data
  ri_admin_id <- .join_admin_cols(ri_data, .unique = TRUE)
  l_ri_bs <- if (!is.null(birth_seasonality)) {
    length(ri_admin_id %n% .join_admin_cols(birth_seasonality))
  } else {
    Inf
  }
  n_ri <- nrow(ri_data)
  l_ri <- length(ri_admin_id)
  msg <- character()
  if (n_ri_lb == 0L || l_ri_bs == 0L) {
    if (n_ri_lb == 0L) {
      msg <- "'ri_data' must have at least some matching admin units and
      time points with 'live_births'"
    }
    if (l_ri_bs == 0L) {
      msg <- c(
        msg,
        "'ri_data' must have at least some matching admin units with 'birth_seasonality'"
      )
    }

    abort_on_condition_fail(
      condition = FALSE,
      msg = c("Complete data mismatch:", rlang::set_names(msg, '*')),
      .call = rlang::current_call()
    )
  } else if (n_ri_lb < n_ri || l_ri_bs < l_ri) {
    if (n_ri_lb < n_ri) {
      msg <- sprintf(
        "%d rows will be lost due to mismatches of some admin units and time points in
        'ri_data' with 'live_births'",
        n_ri - n_ri_lb
      )
    }
    if (l_ri_bs < l_ri) {
      msg <- c(
        msg,
        sprintf(
          "%d admin units are not present both in 'ri_data' and 'birth_seasonality', '%s'",
          l_ri - l_ri_bs,
          paste(ri_admin_id, collapse = "', '", sep = "' and '")
        )
      )
    }

    rlang::warn(
      "pviem_data_partial_match_warn",
      message = c("Data partial match warning:", rlang::set_names(msg, '*')),
      call = rlang::current_call()
    )
  }

  invisible(TRUE)
}

#' @rdname validate_all_data
#'
#' @description
#' - `validate_vs_info()`: Validate vaccination schedule table.
#'
#' @details
#'
#' # Validation rules
#'
#' ## Vaccination schedule table
#' - Must contain the columns specified in [dummy_vs_info] if `preprocessed = FALSE` or
#'   [prep_dummy_vs_info] otherwise.
#' - Columns must conform to the rules specified in [dummy_vs_info] or [prep_dummy_vs_info],
#'   depending on the value of `preprocessed`.
#'
#' @export
#'
validate_vs_info <- function(vs_info, ..., preprocessed = FALSE) {
  df_name <- 'vs_info' #|> rlang::enexpr() |> rlang::as_label()
  req_cols_type <- pviem_env$DATA_SPECS$vs_info |>
    with(if (preprocessed) type[req_cols] else type[raw_cols])
  id_cols <- if (preprocessed) {
    pviem_env$DATA_SPECS$vs_info$id_cols
  } else {
    pviem_env$DATA_SPECS$vs_info$id_cols_raw
  }

  abort_unused_args()
  abort_bad_arg_type(vs_info, 'data.frame', null.ok = FALSE, .call = rlang::current_call())
  abort_empty_data(vs_info, df_name = df_name, .call = rlang::current_call())
  abort_bad_col_set(vs_info, names(req_cols_type), df_name = df_name, is = 'both', .call = rlang::current_call())
  abort_bad_col_type(vs_info, req_cols_type, df_name = df_name, .call = rlang::current_call())

  #! Convert vs_info to data.table if not already
  vs_info <- to_dt(vs_info)

  abort_duplicated_rows(vs_info, id_cols = id_cols, df_name = df_name, .call = rlang::current_call())

  # Consistency check -- This is also done for efficacy data
  check_vs_ok <- vs_info[
    order(if (preprocessed) dose else dose_num),
    {
      check_dose <- "OK"
      check_age <- "OK"

      if (preprocessed) {
        dose_num_patt <- get_pattern("dose_num", which = 'regex')
        dose_num <- stringi::stri_extract_last_charclass(dose, dose_num_patt) |> as.numeric()
      } else {
        age_unit <- tolower(age_unit)
        age <- data.table::fcase(
          age_unit == "week" , age / 52 , age_unit == "month" , age / 12 ,
          default = age
        )
      }

      first_idx <- dose_num[1]
      if (!(first_idx %in% 0:1)) {
        check_dose <- "IFD"
      } else if (!is_consecutive(dose_num)) {
        check_dose <- "NCD"
      }

      if (is.unsorted(age)) {
        check_age <- "UOA"
      }

      list(dose = check_dose, age = check_age)
    },
    by = "vaccine"
  ]

  cols_to_check <- c("dose", "age")
  check_vs_ok <- check_vs_ok[
    rowSums(check_vs_ok[, .SD, .SDcols = cols_to_check] != "OK", na.rm = TRUE) > 0
  ]

  n <- nrow(check_vs_ok)
  legend <- NULL
  if (n > 0) {
    legends <- c(
      "OK" = "All checks passed",
      "IFD" = "Inconsistent first dose number - First dose number should be either 0 or 1 for each vaccine.",
      "NCD" = "Non-consecutive doses - Dose numbers should be consecutive for each vaccine.",
      "UOA" = "Unordered age values - Age values must be in the same order as the dose numbers."
    )
    legend <- Filter(
      \(name) {
        check_vs_ok[,
          any(sapply(.SD, \(x) any(x == name))),
          .SDcols = cols_to_check
        ]
      },
      names(legends)
    )
    legend <- paste(legend, '->', legends[legend]) |> rlang::set_names("*")
    if (!preprocessed) {
      data.table::setnames(check_vs_ok, "dose", "dose_num")
    }
  }
  abort_on_condition_fail(
    n == 0,
    c(
      "Invalid vaccination schedule checks:",
      "x" = "Some checks have failed. See the table below for details:",
      "#--------------#",
      utils::capture.output(as.data.frame(check_vs_ok)),
      "#--------------#",
      # "",
      "i" = "The meaning of the check codes are given in the legend below:",
      "#--------------#",
      "# Legend",
      "#--------",
      legend,
      "#--------------#"
    ),
    .call = rlang::current_call()
  )

  invisible(TRUE)
}

#' @rdname validate_all_data
#'
#' @description
#' - `validate_efficacy()`: Validate efficacy data.
#'
#' @details
#'
#' # Validation rules
#'
#' ## Efficacy estimates table
#' - Must contain the columns specified in [efficacy_default] if `preprocessed = FALSE` or
#'   [prep_dummy_efficacy] otherwise.
#' - Columns must conform to the rules specified in [efficacy_default] or [prep_dummy_efficacy],
#'   depending on the value of `preprocessed`.
#'
#' @export
#'
validate_efficacy <- function(efficacy, vs_info, ..., preprocessed = FALSE) {
  is_vs_prep <- !('dose_num' %in% names(vs_info))
  validate_vs_info(vs_info, preprocessed = is_vs_prep)

  df_name <- 'efficacy' #|> rlang::enexpr() |> rlang::as_label()
  req_cols_type <- pviem_env$DATA_SPECS$efficacy |>
    with(if (preprocessed) type[req_cols] else type[raw_cols])
  id_cols <- if (preprocessed) {
    pviem_env$DATA_SPECS$efficacy$id_cols
  } else {
    pviem_env$DATA_SPECS$efficacy$id_cols_raw
  }

  abort_unused_args()
  abort_bad_arg_type(efficacy, 'data.frame', null.ok = FALSE, .call = rlang::current_call())
  abort_empty_data(efficacy, df_name = df_name, .call = rlang::current_call())
  abort_bad_col_set(efficacy, names(req_cols_type), df_name = df_name, is = 'both', .call = rlang::current_call())
  abort_bad_col_type(
    efficacy,
    req_cols_type,
    df_name = df_name,
    vaccine = vs_info$vaccine,
    .call = rlang::current_call()
  )

  #! Convert efficacy to data.table if not already or make a copy to avoid modifying the original data frame
  efficacy <- to_dt(efficacy, copy = TRUE)

  abort_duplicated_rows(efficacy, id_cols = id_cols, df_name = df_name, .call = rlang::current_call())

  #  Consistency check -- This is also done for vs_info data
  if (!preprocessed) {
    efficacy[,
      type := data.table::fifelse(
        grepl(pviem_env$EFFICACY_TYPE_PATT$n_doses, type, perl = TRUE, ignore.case = TRUE),
        'n-doses',
        'per-dose'
      )
    ]
  }
  dose_num_patt <- get_pattern("dose_num", which = 'regex')
  vax_first_idx <- to_dt(vs_info)[,
    .(
      first_idx = min(
        if (is_vs_prep) as.numeric(stringi::stri_extract_last_charclass(dose, dose_num_patt)) else dose_num
      )
    ),
    by = "vaccine"
  ]

  check_eff_ok <- efficacy[
    order(if (preprocessed) dose else dose_num),
    {
      check_dose <- "OK"
      check_eff <- "OK"
      check_range <- "OK"
      check_type <- "OK"

      first_idx <- vax_first_idx[sapply(vaccine, \(vax) grepl(vax, vaccine_type, perl = TRUE)), first_idx]
      if (preprocessed) {
        dose_num <- stringi::stri_extract_last_charclass(dose, dose_num_patt) |> as.numeric()
      } else {
        if (length(unique(type)) > 1) {
          check_type <- "IET"
        }
        vaccine <- NA_character_
      }
      if (dose_num[1] != first_idx) {
        check_dose <- "IFD"
      } else if (!is_consecutive(dose_num)) {
        check_dose <- "NCD"
      }

      is_n_doses <- preprocessed || type[1] == "n-doses"
      if (is_n_doses && is.unsorted(efficacy)) {
        check_eff <- "UOE"
      }

      from <- unique(from)
      to <- unique(to)
      if (length(from) > 1 || length(to) > 1) {
        check_range <- "ITR"
      } else if (!any(is.na(c(from, to))) && from > to) {
        check_range <- "NVR"
      }

      list(
        vaccine = vaccine[1],
        type = check_type,
        dose = check_dose,
        efficacy = check_eff,
        range = check_range
      )
    },
    by = c("serotype", "vaccine_type")
  ]

  cols_to_check <- c("type", "dose", "efficacy", "range")
  check_eff_ok <- check_eff_ok[
    rowSums(check_eff_ok[, .SD, .SDcols = cols_to_check] != "OK", na.rm = TRUE) > 0
  ]

  n <- nrow(check_eff_ok)
  legend <- NULL
  if (n > 0) {
    legends <- c(
      "OK" = "All checks passed",
      "IET" = "Inconsistent efficacy type - All efficacy types (in 'type' column) should be the same for a given vaccine type and serotype pair",
      "IFD" = "Inconsistent first dose number - First dose number should match the first dose number in the vaccination schedule ('vs_info')",
      "NCD" = "Non-consecutive doses - Dose numbers should be consecutive",
      "UOE" = "Unordered efficacy values - Efficacy values must be in the same order as the dose numbers",
      "ITR" = "Inconsistent time range - Time range must be the same for all doses for a given vaccine type and serotype",
      "NVR" = "Invalid time range - The start time ('from') must be less than or equal to the end time ('to')"
    )
    legend <- Filter(
      \(name) {
        check_eff_ok[,
          any(sapply(.SD, \(x) any(x == name))),
          .SDcols = cols_to_check
        ]
      },
      names(legends)
    )
    legend <- paste(legend, '->', legends[legend]) |> rlang::set_names("*")
    if (preprocessed) {
      check_eff_ok[, type := NULL]
    } else {
      check_eff_ok[, vaccine := NULL]
      data.table::setnames(check_eff_ok, "dose", "dose_num")
    }
  }
  abort_on_condition_fail(
    n == 0,
    c(
      "Invalid efficacy checks",
      "Some checks have failed. See the table below for details:",
      "#--------------#",
      utils::capture.output(as.data.frame(check_eff_ok)),
      "#--------------#",
      # "",
      "The meaning of the check codes are given in the legend below:",
      "#--------------#",
      "# Legend",
      "#--------",
      legend,
      "#--------------#"
    ),
    .call = rlang::current_call()
  )

  invisible(TRUE)
}

#' @rdname validate_all_data
#'
#' @description
#' - `validate_ri_data()`: Validate routine immunization data.
#'
#' @details
#'
#' # Validation rules
#'
#' ## Routine immunization data
#' - Columns name and specifications must conform to the rules specified in [dummy_monthly_ri_data]
#'   or [dummy_yearly_ri_data] depending on whether the data is monthly or yearly, which is determined
#'   by the `monthly` argument in [config_pviem()].
#'
#' @export
#'
validate_ri_data <- function(ri_data, vs_info) {
  validate_vs_info(vs_info, preprocessed = TRUE)
  df_name <- 'ri_data' #|> rlang::enexpr() |> rlang::as_label()

  abort_bad_arg_type(ri_data, 'data.frame', null.ok = FALSE, .call = rlang::current_call())
  abort_empty_data(ri_data, df_name = df_name, .call = rlang::current_call())

  # Dose column names consistency check
  dose_num_patt <- get_pattern("dose_num", which = 'regex')
  dose_cols <- Filter(\(colname) grepl(dose_num_patt, colname, perl = TRUE), names(ri_data))
  check_dose_cols <- {
    invalid_dcols <- dose_cols %//% vs_info$dose
    msg <- character()
    if (length(invalid_dcols) > 0) {
      msg <- sprintf(
        paste(
          "All dose columns must appear in the vaccination schedule ('vs_info') dose column.",
          "Dose columns in '%s' not found in 'vs_info' are: '%s'.",
          "Note that all column names ending with a digit are considered dose columns."
        ),
        df_name,
        paste(invalid_dcols, collapse = "', '")
      )
    } else {
      dose_patt <- get_pattern("dose", which = 'regex', vaccine = vs_info$vaccine, exact = TRUE)
      vax_patt <- get_pattern("vaccine", which = 'alias', vaccine = vs_info$vaccine)

      vax_first_idx <- to_dt(vs_info)[,
        .(first_idx = min(as.numeric(stringi::stri_extract_last_charclass(dose, dose_num_patt)))),
        by = "vaccine"
      ]
      unmatched <- dose_cols[!grepl(dose_patt, dose_cols, perl = TRUE)]
      if (length(unmatched) > 0) {
        msg <-
          sprintf(
            paste(
              "Dose column name(s) ['%s'] do(es)n't match the format <vaccine><dose_num> with <vaccine>",
              "being one of [%s] and <dose_num>, a positive one digit integer representing the dose number"
            ),
            paste(unmatched, collapse = "', '"),
            paste(vs_info$vaccine, collapse = "', '")
          )
      } else {
        consecutive <- stringi::stri_extract_first_regex(dose_cols, vax_patt) |>
          unique() |>
          sapply(\(vax) {
            vax_doses <- Filter(\(x) grepl(vax, x, perl = TRUE), dose_cols) |>
              stringi::stri_extract_last_charclass(dose_num_patt) |>
              as.numeric() |>
              sort()
            all(vax_doses == seq_along(vax_doses) + vax_first_idx[vaccine == vax, first_idx] - 1)
          }) |>
          Filter(\(x) !x, x = _)

        if (length(consecutive) > 0) {
          msg <- sprintf(
            paste(
              "Dose column name(s) ['%s'] do(es)n't match the expected format. For each vaccine dose column,",
              "you should use consecutive dose numbers starting from the first dose as stated in the vaccination schedule."
            ),
            paste(names(consecutive), collapse = "', '")
          )
        }
      }
    }
    msg
  }

  abort_on_condition_fail(
    length(check_dose_cols) == 0,
    c("Invalid dose columns in 'ri_data'", msg),
    .call = rlang::current_call()
  )

  birth_col_ <- pviem_env$col_map$birth %n% names(ri_data)
  # dose_cols <- c(dose_cols, birth_col_)
  req_cols_type <- pviem_env$DATA_SPECS$ri_data |>
    with(c(type[c(req_cols, birth_col_)], type_fn(dose_cols)))
  id_cols <- pviem_env$DATA_SPECS$ri_data$id_cols

  abort_bad_col_set(ri_data, names(req_cols_type), df_name = df_name, is = 'both', .call = rlang::current_call())
  abort_bad_col_type(ri_data, req_cols_type, df_name = df_name, .call = rlang::current_call())
  ri_data <- to_dt(ri_data)
  abort_duplicated_rows(ri_data, id_cols = id_cols, df_name = df_name, .call = rlang::current_call())
  abort_non_consecutive_time(ri_data, df_name = df_name, .call = rlang::current_call())

  invisible(TRUE)
}

#' @title Validate live births data
#' @description
#' `r lifecycle::badge("deprecated")`
#'
#' This function is deprecated as of version 0.2.0. Live births are now a
#' column of the routine immunization data, named by the `birth` argument of
#' [config_pviem()], and are validated by [validate_ri_data()].
#'
#' @param live_births `[data.frame]` Number of live births per administrative
#' unit and year, as in [dummy_live_births].
#'
#' @return `TRUE` invisibly if the data are valid; an error otherwise.
#'
#' @examples
#' \dontshow{
#' # Save the current configuration before this example changes it.
#' # config_pviem() changes the configuration for the whole R session, so an
#' # example must give the user back the configuration they had before it ran.
#' .old_config <- get_pviem_config()
#' }
#' # Deprecated: include live births in the routine immunization data instead
#' config_pviem(admin = "dist_code")
#' validate_live_births(dummy_live_births)
#'
#' # The replacement: the birth column is validated with the other columns
#' config_pviem(admin = c("prov_code", "dist_code"))
#' validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info)
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
#' }
#'
#' @seealso [validate_ri_data()], [config_pviem()]
#' @export
#'
validate_live_births <- function(live_births) {
  lifecycle::deprecate_warn(
    when = "0.2.0",
    what = "validate_live_births()",
    details = paste(
      "Please include live births data in the routine immunization data ('ri_data') with the column",
      "name specified in the 'birth' argument of config_pviem() and validate using validate_ri_data() instead."
    )
  )
  df_name <- 'live_births' #|> rlang::enexpr() |> rlang::as_label()
  req_cols_type <- pviem_env$DATA_SPECS$live_births |> with(type[req_cols])
  id_cols <- pviem_env$DATA_SPECS$live_births$id_cols

  abort_bad_arg_type(live_births, 'data.frame', null.ok = FALSE, .call = rlang::current_call())
  abort_empty_data(live_births, df_name = df_name, .call = rlang::current_call())
  abort_bad_col_set(live_births, names(req_cols_type), df_name = df_name, is = 'both', .call = rlang::current_call())
  abort_bad_col_type(live_births, req_cols_type, df_name = df_name, .call = rlang::current_call())
  live_births <- to_dt(live_births)
  abort_duplicated_rows(live_births, id_cols = id_cols, df_name = df_name, .call = rlang::current_call())
  abort_non_consecutive_time(live_births, df_name = df_name, .call = rlang::current_call())

  invisible(TRUE)
}

#' @rdname validate_all_data
#'
#' @description
#' - `validate_birth_seasonality()`: Validate birth seasonality data.
#'
#' @details
#'
#' # Validation rules
#'
#' ## Birth seasonality data
#' - Columns name and specifications must conform to the rules specified in [dummy_birth_seasonality].
#'
#' @export
#'
validate_birth_seasonality <- function(birth_seasonality) {
  df_name <- 'birth_seasonality' #|> rlang::enexpr() |> rlang::as_label()
  req_cols_type <- pviem_env$DATA_SPECS$birth_seasonality |> with(type[req_cols])
  id_cols <- pviem_env$DATA_SPECS$birth_seasonality$id_cols

  abort_bad_arg_type(birth_seasonality, 'data.frame', null.ok = FALSE, .call = rlang::current_call())
  abort_empty_data(birth_seasonality, df_name = df_name, .call = rlang::current_call())
  abort_bad_col_set(
    birth_seasonality,
    names(req_cols_type),
    df_name = df_name,
    is = 'both',
    .call = rlang::current_call()
  )
  abort_bad_col_type(birth_seasonality, req_cols_type, df_name = df_name, .call = rlang::current_call())
  abort_out_of_range(
    unique(birth_seasonality[[pviem_env$col_map$month]]),
    1,
    12,
    arg_name = 'month',
    df_name = df_name,
    .call = rlang::current_call()
  )

  #! Convert birth_seasonality to data.table if not already or make a copy
  #! to avoid modifying the original data frame (e.g., setorderv)
  birth_seasonality <- to_dt(birth_seasonality, copy = TRUE)

  abort_duplicated_rows(birth_seasonality, id_cols = id_cols, df_name = df_name, .call = rlang::current_call())

  # Check for duplicated or missing months for each admin unit
  #? if monthly is FALSE because shift_prop is computed based on month column in this case
  #* This is to make sure the month column is in the correct order for the next check
  data.table::setorderv(birth_seasonality, pviem_env$col_map$month)
  admin_dup_month <- birth_seasonality[,
    .(ok = .N == 12 && all(.SD[[1]] == 1:12)),
    .SDcols = pviem_env$col_map$month,
    by = c(pviem_env$col_map$admin)
  ][ok == FALSE, .join_admin_cols(.SD, sep = pviem_env$JOIN_SEP, .unique = TRUE)]

  n <- length(admin_dup_month)
  if (n > 0) {
    sp <- if (n == 1) c('', 'has') else c('s', 'have')
    msg <- c(
      "Duplicated/missing month(s)",
      sprintf(
        "%d admin unit%s (%s) %s non-consecutive and/or duplicated month ('%s' column) in '%s' data",
        n,
        sp[1],
        .truncate(admin_dup_month, n = 5),
        sp[2],
        pviem_env$col_map$month,
        df_name
      )
    )
    abort_on_condition_fail(FALSE, msg, admin = admin_dup_month, .call = rlang::current_call())
  }

  invisible(TRUE)
}

#' @rdname validate_all_data
#'
#' @description
#' - `validate_sample_pair()`: Validate sample pair.
#'
#' @details
#'
#' # Validation rules
#'
#' ## Sample pair
#' - Must be a named list without duplicate names.
#' - All the names in the list must be part of the dose column names in `ri_data`.
#' - All the values in the list must be part of the dose column names and birth column name in
#' `ri_data`.
#'
#' @export
#'
validate_sample_pair <- function(sample_pair, ri_data) {
  abort_bad_arg_type(sample_pair, 'list', null.ok = TRUE, .call = rlang::current_call())
  abort_bad_named_list(sample_pair, uniq_names = TRUE, .call = rlang::current_call())
  sp_names <- names(sample_pair)
  unknown <- c(sp_names, unname(unlist(sample_pair))) %//%
    c(names(ri_data) %//% pviem_env$col_map$id_cols, pviem_env$col_map$birth) # Add back birth column
  msg <- NULL
  if (length(unknown) > 0) {
    msg <- sprintf(
      "sample_pair's name/value pairs should strictly be part of dose names in ri_data with the name '%s';
      unknown: '%s'",
      pviem_env$col_map$birth,
      paste(unknown, collapse = "', '")
    )
    msg <- c("Bad sample pair", msg)
  }
  abort_on_condition_fail(is.null(msg), msg = msg, unknown = unknown, .call = rlang::current_call())

  invisible(TRUE)
}

#' @rdname validate_all_data
#'
#' @description
#' - `validate_vax_imm_type()`: Validate vaccine immunity type.
#'
#' @details
#'
#' # Validation rules
#'
#' ## Vaccine immunity type
#' - Must be a named list without duplicate names.
#' - All the names in the list must be part of the vaccine names in `vs_info$vaccine`.
#'
#' @export
#'
validate_vax_imm_type <- function(vax_imm_type, vs_info) {
  abort_bad_arg_type(vax_imm_type, 'list', null.ok = TRUE, .call = rlang::current_call())
  abort_bad_named_list(vax_imm_type, uniq_names = TRUE, .call = rlang::current_call())
  vit_names <- names(vax_imm_type)
  unknown <- names(vax_imm_type) %//% (vs_info$vaccine)
  msg <- NULL
  if (length(unknown) > 0) {
    msg <- paste(
      "vax_imm_type's names should strictly be part of vaccine names in vs_info vaccine column;",
      sprintf("unknown: '%s'", paste(unknown, collapse = "', '"))
    )
    msg <- c("Bad immunity type", msg)
  }
  abort_on_condition_fail(is.null(msg), msg = msg, unknown = unknown, .call = rlang::current_call())

  invisible(TRUE)
}
