#' @param df `[data.table]` The data frame to validate. Should be a data.table object
#' @param req_cols_type `[character(1) = vector]` Named list containing the data required columns as name and a
#' character vector of the possible types for that column as value
#' @param req_cols `[character]` Contains the data required column names.
#' @param df_name `[character]` The data frame name to be printed in the error message for more clarity. Might be
#' `NULL` meaning the validation is not on data.
#' @param arg `[any(1)]` The argument to validate.
#' @param arg_name `[character]` The argument name to be printed in the error message for more clarity. Might be `NULL`
#' meaning the argument name will be retrieved from arg itself.
#' @param preprocessed `[logical(1)]` TRUE means the data is preprocessed while FALSE means it isn't.
#' @param .call The same as `call` arg in [rlang::abort()]
#'
#' @return Throws an error if any validation fails, with descriptive messages or returns invisibly 'TRUE'.
#'
#' @name handlerParams
NULL


#' Abort with a bad argument error
#'
#' @inherit handlerParams
#' @param must `[character(1)]` Describes what the argument must be.
#' @param not `[any(1)]` The actual value of the argument used to get the type of the argument.
#'
#' @keywords internal
#'
abort_bad_arg <- function(arg, must, not = NULL, .call = rlang::caller_env()) {
  msg <- sprintf("%s must %s", arg, must)
  if (!is.null(not)) {
    not <- class(not)
    msg <- sprintf("%s; not %s.", msg, not)
  }

  rlang::abort("pviem_bad_arg_error", message = msg, call = .call, arg = arg, must = must, not = not)
}

#' Abort with a wrong argument type error
#'
#' @inherit handlerParams
#' @param classes `[character]` Class names to check for inheritance with `inherits.`
#' `arg` must inherit from any of the specified classes.
#' @param null.ok `[logical(1)]` Whether `arg` might be 'NULL' if  'TRUE' or not. Default to 'TRUE'
#'
#' @keywords internal
#'
abort_bad_arg_type <- function(
  arg,
  classes,
  null.ok = FALSE,
  must_msg = NULL,
  arg_name = NULL,
  .call = rlang::caller_env()
) {
  arg_name <- arg_name %||% (arg |> rlang::enexpr() |> rlang::as_label())
  check_fn <- if (rlang::is_installed("checkmate")) {
    checkmate::test_multi_class
  } else {
    \(..., null.ok = TRUE) inherits(...) || null.ok && is.null(..1)
  }
  if (!check_fn(arg, classes, null.ok = null.ok)) {
    classes <- paste0(unique(classes), collapse = "'/'")
    must_msg <- must_msg %||% sprintf("be of type '%s'", classes)
    not <- paste0(class(arg), collapse = "'/'")
    msg <- sprintf("%s must %s; not '%s'", arg_name, must_msg, not)

    rlang::abort(
      "pviem_bad_arg_type_error",
      message = c("Bad argument type:", msg),
      call = .call,
      classes = classes,
      not = not,
      null.ok = null.ok,
      arg_name = arg_name
    )
  }
}

#' Abort if ... contains unused arguments
#'
#' @inherit handlerParams
#'
#' @keywords internal
#'
abort_unused_args <- function(.call = rlang::caller_env()) {
  rlang::check_dots_empty(
    env = .call, # Look for ... in the parent function
    call = .call, # Blame the parent function in errors
    error = function(cnd) {
      rlang::abort(
        message = c(
          cnd$message,
          cnd$body,
          "i" = "Be aware that all arguments after '...' must be named.",
          "i" = "See documentation for valid arguments."
        ),
        class = "pviem_unused_arg_error",
        call = .call
      )
    }
  )
}

#' Abort with an empty data error
#'
#' @inherit handlerParams
#'
#' @keywords internal
#'
abort_empty_data <- function(df, df_name, .call = rlang::caller_env()) {
  if (nrow(df) == 0) {
    rlang::abort(
      "pviem_empty_data_error",
      message = c("Empty data:", sprintf("'%s' data must not be empty", df_name)),
      call = .call
    )
  }
}

#' Abort with a bad column type error
#'
#' @inherit handlerParams
#' @param is `['missing'|'unknown'|'both']` Indicates whether to check for missing or unknown columns or both.
#'
#' @keywords internal
#'
abort_bad_col_set <- function(
  df,
  req_cols,
  df_name = NULL,
  is = c('missing', 'unknown', 'both'),
  .call = rlang::caller_env()
) {
  df_name <- df_name %||% (df |> rlang::enexpr() |> rlang::as_label())
  is <- match.arg(is)
  is <- if (is != 'both') is else c('missing', 'unknown')
  cols <- names(df)
  bad_cols <- is |>
    sapply(\(is_) if (is_ == 'missing') req_cols %//% cols else cols %//% req_cols, simplify = FALSE)

  msg <- is |>
    sapply(
      \(is_) {
        n <- length(bad_cols[[is_]])
        if (n > 0) {
          sp <- c('', 'is')
          msg_ <- ''
          if (n > 1) {
            msg_ <- paste(bad_cols[[is_]][-n], collapse = "', '")
            msg_ <- paste0(msg_, "' and '")
            sp <- c('s', 'are')
          }
          msg_ <- sprintf("column%s '%s%s' %s %s", sp[1], msg_, bad_cols[[is_]][n], sp[2], is_)
        }
      }
    ) |>
    unlist()

  if (!is.null(msg)) {
    error_header <- stringi::stri_trans_totitle(
      sprintf("%s column(s) in '%s' data frame:", paste(is, collapse = ' and/or '), df_name),
      opts_brkiter = stringi::stri_opts_brkiter(type = "sentence")
    )
    names(msg) <- rep('*', length(msg))
    rlang::abort(
      "pviem_bad_col_set_error",
      message = c(error_header, msg),
      call = .call,
      df_cols = cols,
      req_cols = req_cols,
      bad_cols = bad_cols,
      df_name = df_name
    )
  }
  invisible(TRUE)
}

#' Abort with a bad column type error
#'
#' @inherit handlerParams
#' @param ... An optional vector of vaccine names to be passed to `get_pattern()`.
#'
#' @keywords internal
#'
abort_bad_col_type <- function(df, req_cols_type, df_name = NULL, ..., .call = rlang::caller_env()) {
  df_name <- df_name %||% (df |> rlang::enexpr() |> rlang::as_label())
  cols <- names(req_cols_type)
  mcols <- list() # m for mismatch
  mtypes <- NULL
  # actual_types <- df[, cols, with = F] |> sapply(class)
  msg <- sprintf("Bad column type(s) in '%s' data:", df_name)
  mmsg <- cols |>
    sapply(\(col) {
      msg_ <- sprintf("'%s' column", col)
      must <- req_cols_type[[col]]
      patt <- if (is.null(must$args)) {
        get_pattern(must$class, exact = TRUE)
      } else {
        vaccine <- if (isTRUE(must$args)) rlang::list2(...)$vaccine else df[[must$args]]
        get_pattern(must$class, vaccine = vaccine, exact = TRUE)
      }

      check <- check_type(
        df[[col]],
        type = patt$base,
        check_fn = patt$check_fn,
        patt = if (is.null(patt$check_fn)) patt$regex,
        description = patt$description,
        allow.na = must$allow.na,
        ignore.case = must$ignore.case %||% patt$ignore.case
      )
      if (is.character(check)) {
        mcols <- c(mcols, col)
        mtypes <- c(mtypes, must$class)
        sprintf("%s %s", msg_, check)
      }
    }) |>
    unlist()

  if (length(mmsg)) {
    msg <- c(msg, rlang::set_names(mmsg, "*"))
    rlang::abort(
      "pviem_bad_col_type_error",
      message = msg,
      call = .call,
      mismatch_cols = rlang::set_names(mcols, mtypes),
      df_name = df_name
    )
  }

  invisible(TRUE)
}

#' Abort with a bad set error
#'
#' @inherit handlerParams
#' @param req_set `[any]` Contains the required set of values.
#'
#' @keywords internal
#'
abort_bad_set <- function(arg, req_set, arg_name = NULL, df_name = NULL, .call = rlang::caller_env()) {
  arg_name <- arg_name %||% (arg |> rlang::enexpr() |> rlang::as_label())
  arg_set <- unique(arg)
  invalid_set <- arg_set %//% req_set
  if (length(invalid_set) > 0) {
    msg <- sprintf(
      "'%s' has invalid value(s): %s; must be in {%s} %s",
      arg_name,
      paste(invalid_set, collapse = ", "),
      paste(req_set, collapse = ", "),
      if (!is.null(df_name)) sprintf("in '%s' data", df_name) else ""
    )
    rlang::abort(
      "pviem_bad_set_error",
      message = msg,
      call = .call,
      req_set = req_set,
      invalid_set = invalid_set,
      arg_name = arg_name
    )
  }
  invisible(TRUE)
}

#' Abort when a set is empty
#'
#' @inherit handlerParams
#' @inheritParams abort_bad_arg
#' @param set `[any]` The set to check.
#' @param na.rm `[logical(1)]` 'TRUE' if NA should be considered as 'NULL' (empty).
#'
#' @keywords internal
#'
abort_empty_set <- function(set, arg_name, must = NULL, na.rm = TRUE, .call = rlang::caller_env()) {
  if (length(set) == 0 || all(sapply(set, is.null, USE.NAMES = FALSE) | na.rm & is.na(set))) {
    must <- must %||% sprintf("not be empty nor all NULL%s", if (na.rm) ' and/or NA' else '')
    msg <- c("Empty set", sprintf("%s must %s.", arg_name, must))
    rlang::abort("pviem_empty_set_error", message = msg, call = .call, set = set)
  }
  invisible(TRUE)
}

#' Abort with a bad match
#'
#' @inherit handlerParams
#' @param patt `[character(1)]` A regular expression pattern to match the argument against.
#' @param must `[character(1)]` A string describing what the argument must be.
#' @param ignore.case `[logical(1)]` Indicates whether to ignore case when matching the pattern.
#'
#' @keywords internal
#'
abort_mismatch <- function(
  arg,
  patt,
  must,
  arg_name = NULL,
  df_name = NULL,
  ignore.case = FALSE,
  .call = rlang::caller_env()
) {
  arg_name <- arg_name %||% (arg |> rlang::enexpr() |> rlang::as_label())
  arg <- unique(arg)
  mismatch <- arg[!grepl(patt, arg, perl = TRUE, ignore.case = isTRUE(ignore.case))]
  if (length(mismatch) > 0) {
    msg <- sprintf(
      "%s'%s' has invalid value(s): %s; must %s",
      if (!is.null(df_name)) sprintf("'%s' data: ", df_name) else "",
      arg_name,
      paste(mismatch, collapse = ", "),
      must
    )
    rlang::abort(
      "pviem_mismatch_error",
      message = c("Pattern mismatch:", msg),
      call = .call,
      pattern = patt,
      mismatch = mismatch,
      arg_name = arg_name,
      df_name = df_name
    )
  }
  invisible(TRUE)
}

#' Abort with a duplicated rows error
#'
#' @inherit handlerParams
#'
#' @keywords internal
#'
abort_duplicated_rows <- function(df, id_cols = NULL, df_name = NULL, .call = rlang::caller_env()) {
  df_name <- df_name %||% (df |> rlang::enexpr() |> rlang::as_label())
  dup_rows <- which(if (is.null(id_cols)) duplicated(df) else duplicated(df[, id_cols, with = FALSE]))
  n <- length(dup_rows)
  if (n > 0) {
    cols_str <- c(" combination of", "all", "s")
    if (!is.null(id_cols)) {
      cols_str[2] <- sprintf("'%s'", paste(id_cols, collapse = "', '"))
      if (n == 1) {
        cols_str[1] <- cols_str[3] <- ""
      }
    }
    msg <- c(
      "Duplicated rows:",
      "x" = sprintf("%d duplicated row(s) found in '%s' data.", n, df_name),
      "i" = sprintf("Rows should be unique by the%s %s column%s.", cols_str[1], cols_str[2], cols_str[3]),
      "i" = sprintf("Duplicated row number(s): %s", .truncate(dup_rows, n = 5))
    )
    rlang::abort(
      "pviem_duplicated_rows_error",
      message = msg,
      call = .call,
      dup_rows = df[dup_rows, ],
      df_name = df_name
    )
  }
  invisible(TRUE)
}

#' Abort if a condition is FALSE
#'
#' @inherit handlerParams
#' @param condition `[logical(1)]` If FALSE will trigger the error.
#' @param msg `[character(1)]` A string containing the error message to display if the condition is FALSE.
#'
#' @keywords internal
#'
abort_on_condition_fail <- function(condition, msg, .call = rlang::caller_env(), ...) {
  if (!condition) {
    rlang::abort("pviem_condition_fail_error", message = msg, call = .call, condition = condition, ...)
  }
  invisible(TRUE)
}

#' Abort if an argument is out of a specified range
#'
#' @inherit handlerParams
#' @param lower `[numeric(1)]` The lower bound of the range.
#' @param upper `[numeric(1)]` The upper bound of the range.
#'
#' @keywords internal
#'
abort_out_of_range <- function(arg, lower, upper, arg_name = NULL, df_name = NULL, .call = rlang::caller_env()) {
  arg_name <- arg_name %||% (arg |> rlang::enexpr() |> rlang::as_label())
  if (any(arg < lower | arg > upper)) {
    msg <- sprintf(
      "'%s' should have value(s) between %g and %g %s",
      arg_name,
      lower,
      upper,
      if (!is.null(df_name)) sprintf("in '%s' data", df_name) else ""
    )
    rlang::abort(
      "pviem_out_of_range_error",
      message = msg,
      call = .call,
      lower = lower,
      upper = upper,
      arg_name = arg_name
    )
  }
  invisible(TRUE)
}

#' Abort if time in a data frame are not consecutive by admin unit
#'
#' @inherit handlerParams
#'
#' @keywords internal
#'
abort_non_consecutive_time <- function(df, df_name, .call = rlang::caller_env()) {
  msg <- sprintf("Non-consective time detected in '%s' data:", df_name)
  df <- df[, pviem_env$col_map$id_cols, with = FALSE]
  data.table::setorderv(df, pviem_env$col_map$time)

  # Check if year is consecutive
  check_year <- df[,
    unique(.SD),
    .SDcols = pviem_env$col_map$year,
    by = c(pviem_env$col_map$admin)
  ][,
    .(ok = is_consecutive(.SD[[1]])),
    by = c(pviem_env$col_map$admin)
  ][ok == FALSE, .join_admin_cols(.SD, sep = pviem_env$JOIN_SEP, .unique = TRUE)]

  # Check if month is consecutive
  check_month <- character()
  if (pviem_env$col_map$monthly) {
    admin_year_cols <- with(pviem_env$col_map, c(admin, year))
    .checker <- function(dt, .range) {
      dt[,
        .(ok = .N == (.range[2] - .range[1] + 1) && all(.SD[[1]] == .range[1]:.range[2])),
        by = c(admin_year_cols)
      ][ok == FALSE, ]
    }
    yrange <- range(df[[pviem_env$col_map$year]])

    check_month_first_year <- check_month <- check_month_last_year <- NULL
    if (yrange[1] == yrange[2]) {
      # If only one year, check month for the whole year
      check_month <- df[,
        .checker(.SD, .range = range(.SD[[pviem_env$col_map$month]])),
      ]
    } else {
      # First year check
      check_month_first_year <- df[
        get(pviem_env$col_map$year) == yrange[1],
        .checker(.SD, .range = c(min(.SD[[pviem_env$col_map$month]]), 12)),
      ]
      if (yrange[1] != yrange[2]) {
        # Middle years check (if more than 1 year)
        if (length(unique(df[[pviem_env$col_map$year]])) > 2) {
          check_month <- df[
            data.table::between(get(pviem_env$col_map$year), yrange[1], yrange[2], incbounds = FALSE),
            .checker(.SD, .range = c(1, 12))
          ]
        }
        # Last year check
        check_month_last_year <- df[
          get(pviem_env$col_map$year) == yrange[2],
          .checker(.SD, .range = c(1, max(.SD[[pviem_env$col_map$month]]))),
        ]
      }
    }
    check_month <- data.table::rbindlist(list(check_month_first_year, check_month, check_month_last_year))[,
      .join_admin_cols(.SD, admin_cols = admin_year_cols, sep = pviem_env$JOIN_SEP, .unique = TRUE)
    ]
  }

  ny <- length(check_year)
  nm <- length(check_month)
  if (ny > 0 || nm > 0) {
    msg_body <- c(
      if (ny > 0) {
        "x" <- sprintf(
          "Non-consecutive year(s) for %d admin unit(s): %s.",
          ny,
          .truncate(check_year, n = 5)
        )
      },
      if (nm > 0) {
        "x" <- sprintf(
          "Non-consecutive month(s) for %d admin unit-year pair(s): %s.",
          nm,
          .truncate(check_month, n = 5)
        )
      }
    )
    rlang::abort(
      "pviem_non_consecutive_time_error",
      message = c(msg, msg_body),
      admin = stats::setNames(list(check_year, check_month), with(pviem_env$col_map, c(year, month))),
      df_name = df_name,
      call = .call
    )
  }

  invisible(TRUE)
}

#' Abort if a function doesn't have a specific signature
#'
#' @inherit handlerParams
#' @param fun `[function(1)]` - The function to validate
#' @param required_args `[character]` - The function's required argument names
#'
#' @param test_cases `[test_case]` - A list of objects created with `create_test_case()`.
#'
#' @keywords internal
#'
abort_bad_function_signature <- function(
  fun,
  required_args,
  test_cases = NULL,
  no_extra_args = FALSE,
  .call = rlang::caller_env()
) {
  # Check if `fun` is actually a function
  if (!is.function(fun)) {
    abort_bad_arg(arg = "fun", must = "be a function", not = fun, .call = call)
  }

  # Extract the formal arguments of the user-provided function
  fun_args <- rlang::fn_fmls_names(fun)
  msg <- NULL

  # Check if the required arguments are present
  missing_args <- required_args %//% fun_args
  if (length(missing_args)) {
    msg <- sprintf(
      "The provided function must contain the following arguments: '%s'; missing: '%s'.",
      paste(required_args, collapse = "', '"),
      paste(missing_args, collapse = "', '")
    )
  } else if (no_extra_args && length(fun_args) > length(required_args) && !"..." %in% fun_args) {
    # Check if there are extra arguments
    extra_args <- fun_args %//% required_args
    msg <- sprintf(
      "The provided function has extra arguments ('%s') which will be ignored. Consider using '...' to capture them gracefully.",
      paste(extra_args, collapse = "', '")
    )
  } else if (!is.null(test_cases)) {
    # Validate the function against each test case
    if (all(sapply(test_cases, class) == 'test_case')) {
      for (test_case in test_cases) {
        test_desc <- sprintf("Validation failed (%s)", test_case$description %||% '')

        # Execute the user's function with this test case's data
        test_result <- tryCatch(
          do.call(fun, test_case$input_data),
          error = function(e) {
            msg <- sprintf("%s: Function execution error: %s", test_desc, e$message)
          }
        )

        # Evaluate the output checks
        if (is.null(msg)) {
          for (check_expr in test_case$checks) {
            if (!eval(check_expr, envir = c(test_case$input_data, list(output = test_result)))) {
              msg <- sprintf("%s: Check failed for expression: %s", test_desc, deparse(check_expr))
              break
            }
          }
        }
        if (!is.null(msg)) break
      }
    } else {
      # Validate that test_cases is a list of 'test_case' objects (SAFEGUARD FOR DEV)
      abort_bad_arg(arg = "test_cases", must = "be a list of 'test_case' objects", not = test_cases, .call = call)
    }
  }
  if (!is.null(msg)) {
    rlang::abort(
      "pviem_bad_function_signature_error",
      message = c("Bad function signature", msg),
      call = .call,
      fun_args = fun_args,
      required_args = required_args,
      missing_args = missing_args,
      test_cases = test_cases,
      no_extra_args = no_extra_args
    )
  }

  invisible(TRUE)
}

#' Abort if a list is unnamed or patially named
#'
#' @inherit handlerParams
#'
#' @keywords internal
#'
abort_bad_named_list <- function(arg, uniq_names = FALSE, arg_name = NULL, .call = rlang::caller_env()) {
  arg_name <- arg_name %||% (arg |> rlang::enexpr() |> rlang::as_label())

  list_names <- names(arg)
  is_named_list <- length(arg) == sum(list_names != "", na.rm = TRUE)
  uniq_names <- uniq_names && length(unique(list_names)) < length(list_names)
  msg <- NULL
  if (!is_named_list || uniq_names) {
    msg <- sprintf("%s must be a fully named list", arg_name)
    if (uniq_names) {
      msg <- paste(msg, "with the names being unique")
    }
    msg <- c("Bad named list", msg)
    rlang::abort("pviem_bad_named_list_error", message = msg, call = .call, arg_name = arg_name)
  }

  invisible(TRUE)
}
