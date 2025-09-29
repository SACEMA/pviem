#' @param df The data frame to validate.
#' @param req_cols_type Named list containing the data required columns as name and a character vector of the
#' possible types for that column as value
#' @param req_cols A character vector containing the data required column names.
#' @param df_name The data frame name to be printed in the error message for more clarity. Might be NULL meaning
#' the validation is not on data.
#' @param arg The argument to validate.
#' @param arg_name The argument name to be printed in the error message for more clarity. Might be NULL meaning
#' the argument name will be retrieved from arg itself.
#' @param preprocessed TRUE means the data is preprocessed while FALSE means it isn't.
#'
#' @name handlerParams
NULL


#' Abort with a bad argument error
#'
#' @inheritParams handlerParams
#' @param must A character string describing what the argument must be.
#' @param not The actual value of the argument used to get the type of the argument.
#'
#' @return This function does not return anything. It aborts with an error.
#'
#' @keywords internal
#'
abort_bad_arg <- function(arg, must, not = NULL) {
  msg <- sprintf("%s must %s", arg, must)
  if (!is.null(not)) {
    not <- typeof(not)
    msg <- sprintf("%s; not %s.", msg, not)
  }

  rlang::abort("pviem_bad_arg_error", message = msg, arg = arg, must = must, not = not)
}

#' Abort with a bad column type error
#'
#' @inheritParams handlerParams
#' @param is A character string indicating whether to check for 'missing' or 'unknown' columns or 'both'.
#'
#' @keywords internal
#'
abort_bad_col_set <- function(df, req_cols, df_name = NULL, is = c('missing', 'unknown', 'both')) {
  df_name <- df_name %||% (df |> rlang::enexpr() |> rlang::as_label())
  is <- match.arg(is)
  is <- if (is != 'both') is else c('missing', 'unknown')
  # df_name <- df_name %||% ''
  cols <- names(df)
  bad_cols = is |>
    sapply(\(is_) if (is_ == 'missing') setdiff(req_cols, cols) else setdiff(cols, req_cols), simplify = F)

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
    error_header <- stringr::str_to_sentence(paste(
      paste(is, collapse = ' and/or '),
      sprintf("column(s) in '%s' data frame", df_name)
    ))
    names(msg) <- rep('*', length(msg))
    rlang::abort(
      "pviem_bad_col_set_error",
      message = c(error_header, msg),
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
#' @inheritParams handlerParams
#'
#' @keywords internal
#'
abort_bad_col_type <- function(df, req_cols_type, df_name = NULL) {
  df_name <- df_name %||% (df |> rlang::enexpr() |> rlang::as_label())
  cols <- names(req_cols_type)
  mcols = list()
  actual_types <- df[cols] |> sapply(class)
  msg <- sprintf("Colum(s) type mismatch in '%s' data:", df_name)
  mmsg <- cols |>
    sapply(\(col) {
      must <- req_cols_type[[col]]
      not <- actual_types[[col]]
      if (!(not %in% must)) {
        mcols <- c(mcols, list(must = must, not = not))
        if (length(must) > 1) {
          must <- paste(must, collapse = " or ")
        }
        sprintf("'%s' must be of type %s; not %s", col, must, not)
      } else {
        NULL
      }
    }) |>
    unlist()

  if (length(mmsg)) {
    msg <- c(msg, stats::setNames(mmsg, rep("x", length(mmsg))))
    rlang::abort("pviem_bad_col_type_error", message = msg, mismatch_cols = mcols, df_name = df_name)
  }
  invisible(TRUE)
}

#' Abort with a bad set error
#'
#' @inheritParams handlerParams
#' @param req_set A vector containing the required set of values.
#'
#' @keywords internal
#'
abort_bad_set <- function(arg, req_set, arg_name = NULL, df_name = NULL) {
  arg_name <- arg_name %||% (arg |> rlang::enexpr() |> rlang::as_label())
  arg_set <- unique(arg)
  invalid_set <- setdiff(arg_set, req_set)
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
      req_set = req_set,
      invalid_set = invalid_set,
      arg_name = arg_name
    )
  }
  invisible(TRUE)
}

#' Abort with a bad match
#'
#' @inheritParams handlerParams
#' @param patt A regular expression pattern to match the argument against.
#' @param must A character string describing what the argument must be.
#' @param ignore.case A logical indicating whether to ignore case when matching the pattern.
#'
#' @keywords internal
#'
abort_mismatch <- function(arg, patt, must, arg_name = NULL, df_name = NULL, ignore.case = FALSE) {
  arg_name <- arg_name %||% (arg |> rlang::enexpr() |> rlang::as_label())
  mismatch <- arg[!grepl(patt, unique(arg), perl = TRUE, ignore.case = ignore.case)]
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
      message = msg,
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
#' @inheritParams handlerParams
#'
#' @keywords internal
#'
abort_duplicated_rows <- function(df, df_name = NULL) {
  df_name <- df_name %||% (df |> rlang::enexpr() |> rlang::as_label())
  dup_rows <- df[duplicated(df), ]
  n <- nrow(dup_rows)
  if (n > 0) {
    row_nums <- rownames(dup_rows)
    msg <- sprintf(
      "%d duplicated row(s) found in '%s' data at row number(s): %s",
      n,
      df_name,
      paste(row_nums, collapse = ", ")
    )
    rlang::abort("pviem_duplicated_rows_error", message = msg, dup_rows = dup_rows, df_name = df_name)
  }
  invisible(TRUE)
}

#' Abort if a condition is FALSE
#'
#' @inheritParams handlerParams
#' @param condition A logical condition that if FALSE will trigger the error.
#' @param msg A character string containing the error message to display if the condition is FALSE.
#'
#' @keywords internal
#'
abort_on_condition_fail <- function(condition, msg) {
  if (!condition) {
    rlang::abort("pviem_condition_fail_error", message = msg, condition = condition)
  }
  invisible(TRUE)
}

#' Abort if an argument is out of a specified range
#'
#' @inheritParams handlerParams
#' @param lower The lower bound of the range.
#' @param upper The upper bound of the range.
#'
#' @keywords internal
#'
abort_out_of_range <- function(arg, lower, upper, arg_name = NULL, df_name = NULL) {
  arg_name <- arg_name %||% (arg |> rlang::enexpr() |> rlang::as_label())
  if (any(arg < lower | arg > upper)) {
    msg <- sprintf(
      "'%s' should have value(s) between %g and %g %s",
      arg_name,
      lower,
      upper,
      if (!is.null(df_name)) sprintf("in '%s' data", df_name) else ""
    )
    rlang::abort("pviem_out_of_range_error", message = msg, lower = lower, upper = upper, arg_name = arg_name)
  }
  invisible(TRUE)
}

#' Abort if years in a data frame are not consecutive by dist_code
#'
#' @inheritParams handlerParams
#'
#' @keywords internal
#'
abort_non_consecutive_years <- function(df, df_name) {
  check_year <- df %>%
    dplyr::summarise(ok = is_consecutive(year), .by = 'dist_code') %>%
    dplyr::filter(!ok) %>%
    dplyr::pull(dist_code)

  n = length(check_year)
  if (n > 0) {
    msg = ""
    sp <- c('', 'has')
    if (nrow(check_year) > 1) {
      msg <- sprintf("%s' and '", paste(check_year[-n], collapse = "', '"))
      sp <- c('s', 'have')
    }
    msg <- c(
      "Non-consective year(s)",
      sprintf(
        "District%s '%s%s', %s non-consecutive and/or dupplicated year(s) in %s data",
        sp[1],
        msg,
        check_year[n],
        df_name
      )
    )
    rlang::abort("pviem_non_consecutive_years_error", message = msg, df_name = df_name)
  }
  invisible(TRUE)
}
