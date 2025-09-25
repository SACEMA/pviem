#' @keywords internal
#' Abort with a bad argument error
abort_bad_arg <- function(arg, must, not = NULL) {
  msg <- sprintf("%s must %s", arg, must)
  if (!is.null(not)) {
    not <- typeof(not)
    msg <- sprintf("%s; not %s.", msg, not)
  }

  rlang::abort("error_bad_arg",
        message = msg,
        arg = arg,
        must = must,
        not = not
  )
}

#' @keywords internal
#' Abort with a missing columns error
abort_missing_cols <- function(df, req_cols, df_name = NULL) {
  df_name <- df_name %||% ''
  cols <- names(df)
  missing_cols <- setdiff(req_cols, cols)
  n <- length(missing_cols)
  if (n > 0) {
    sp <- c('', 'is')
    msg <- ''
    if (n > 1) {
      msg <- paste(missing_cols[-n], collapse = "', '")
      msg <- paste0(msg, ' and ')
      sp <- c('s', 'are')
    }
    msg <- sprintf("column%s '%s%s' %s missing from the data frame '%s'", sp[1], msg, missing_cols[n], sp[2], df_name)

    rlang::abort("error_missing_cols",
                 message = msg,
                 cols = cols,
                 req_cols = req_cols,
                 missing_cols = missing_cols,
                 df_name = df_name
    )
  } else {
    invisible(TRUE)
  }
}

#' @keywords internal
#' Abort with a bad column type error
abort_bad_col_type <- function(df, req_cols, df_name) {
  cols <- names(req_cols)
  mcols = list()
  actual_types <- df[cols] |> sapply(class)
  msg <- sprintf("colum(s) type mismatch in '%s' data:\n", df_name)
  mmsg <- cols |> sapply(\(col) {
    must <- req_cols[[col]]
    not <- actual_types[[col]]
    if (!(not %in% must)) {
      mcols <- c(mcols, list(must = must, not = not))
      if (length(must) > 1)
        must <- paste(must, collapse = " or ")
      sprintf("- '%s' must be %s; not %s", col, must, not)
    } else NULL
  }) |> unlist() |> paste(collapse = "\n")

  if (nchar(mmsg)) {
    msg <- paste0(msg, mmsg)
    rlang::abort("error_bad_col_type",
                 message = msg,
                 mismatch_cols = mcols,
                 df_name = df_name
    )
  } else {
    invisible(TRUE)
  }
}

#' @keywords internal
#' Abort with a bad set error
abort_bad_set <- function(arg, req_set, arg_name, df_name = NULL) {
  arg_set <- unique(arg)
  invalid_set <- setdiff(arg_set, req_set)
  if (length(invalid_set) > 0) {
    msg <- sprintf("'%s' has invalid value(s): %s; must be in {%s} %s",
                   arg_name,
                   paste(invalid_set, collapse = ", "),
                   paste(req_set, collapse = ", "),
                   if (!is.null(df_name)) sprintf("in '%s' data", df_name) else "")
    rlang::abort("error_bad_set",
                 message = msg,
                 req_set = req_set,
                 invalid_set = invalid_set,
                 arg_name = arg_name
    )
  } else {
    invisible(TRUE)
  }
}

#' @keywords internal
#' Abort with a bad match
abort_mismatch <- function(arg, patt, must, arg_name, df_name = NULL, ignore.case = FALSE) {
  mismatch <- arg[!grepl(patt, unique(arg), perl = TRUE, ignore.case = ignore.case)]
  if (length(mismatch) > 0) {
    msg <- sprintf("%s'%s' has invalid value(s): %s; must %s",
                   if (!is.null(df_name)) sprintf("'%s' data: ", df_name) else "",
                   arg_name,
                   paste(mismatch, collapse = ", "),
                   must)
    rlang::abort("error_mismatch",
                 message = msg,
                 pattern = patt,
                 mismatch = mismatch,
                 arg_name = arg_name,
                 df_name = df_name
    )
  } else {
    invisible(TRUE)
  }
}

#' @keywords internal
#' Abort with a duplicated rows error
abort_duplicated_rows <- function(df, df_name) {
  dup_rows <- df[duplicated(df), ]
  n <- nrow(dup_rows)
  if (n > 0) {
    row_nums <- rownames(dup_rows)
    msg <- sprintf("%d duplicated row(s) found in '%s' data at row number(s): %s",
                   n, df_name, paste(row_nums, collapse = ", "))
    rlang::abort("error_duplicated_rows",
                 message = msg,
                 dup_rows = dup_rows,
                 df_name = df_name
    )
  } else {
    invisible(TRUE)
  }
}
