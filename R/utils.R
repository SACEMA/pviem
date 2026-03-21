#' Check if a vector (of integer) contains consecutive values
#'
#' @param x `[numeric]` A numeric vector
#'
#' @return Logical; TRUE if the values are consecutives, FALSE otherwise.
#'
#' @keywords internal
#'
is_consecutive <- function(x) {
  all(diff(sort(x)) == 1)
}

# Operators
#' Intersection operator
#' @param a `[any]` A vector
#' @param b `[any]` A vector
#' @return The intersection of `a` and `b`
#'
#' @keywords internal
`%n%` <- function(a, b) {
  intersect(a, b)
}
#' Union operator
#' @param a `[any]` A vector
#' @param b `[any]` A vector
#' @return The union of `a` and `b`
#'
#' @keywords internal
`%u%` <- function(a, b) {
  union(a, b)
}
#' Diff operator
#' @param a `[any]` A vector
#' @param b `[any]` A vector
#' @return The difference of `a` and `b` (i.e., elements in `a` not in `b`)
#'
#' @keywords internal
`%//%` <- function(a, b) {
  setdiff(a, b)
}

#' @title Truncate vector
#' @description Truncate a vector to a specified number of elements for concise printing.
#' @param x `[vector]` A vector to be truncated.
#' @param n `[numeric(1)]` The maximum number of elements to display before truncation (default is 5).
#' @return `[character(1)]` A string representation of the truncated vector.
#'
#' @keywords internal
.truncate <- function(x, n = 5) {
  paste(if (length(x) > n) c(x[1:n], "...") else x, collapse = ", ")
}

#' @title Convert data frame to data.table
#' @description Convert a data frame to a data.table in place or by creating a copy.
#' @param df `[data.frame]` A data frame to be converted.
#' @param copy `[logical(1)]` If TRUE, forces creating a copy of the data frame as a data.table
#' even if the input is already a data.table (default is FALSE).
#' @param in_place `[logical(1)]` If TRUE, convert the data frame to a data.table in place if
#' `copy` is FALSE;
#' @return `[data.table]` A data.table representation of the input data frame.
#'
#' @details
#' A data.table copy is created if `copy` is TRUE or if `in_place` is FALSE and the input is not
#' already a data.table. If `in_place` is TRUE but the input is not a data.table, it converts it
#' to a data.table in place. In any these cases, the original data.table is returned as it is.
#'
#' @keywords internal
to_dt <- function(df, copy = FALSE, in_place = FALSE) {
  if (copy || !(in_place || data.table::is.data.table(df))) {
    as.data.table(df)
  } else if (in_place) {
    data.table::setDT(df)
  } else {
    df
  }
}

#' @title Join admin columns
#' @description Join admin columns to create a unique identifier.
#' @param dt `[data.table]` A data.table containing the administrative columns.
#' @param admin_cols `[character]` A vector of column names to join (default to all admin columns set in
#' [setup_pviem()]).
#' @param sep `[character(1)]` A separator to use when joining the columns (default is `r pviem_env$ADMIN_SEP`).
#' @param .unique `[logical(1)]` If TRUE, only unique combinations of the admin columns will be joined
#' (default is FALSE).
#' @return A character vector representing the unique identifier for each row.
#'
#' @keywords internal
.join_admin_cols <- function(
  dt,
  admin_cols = pviem_env$col_map$admin,
  sep = pviem_env$ADMIN_SEP,
  .unique = FALSE
) {
  if (length(admin_cols) > 1) {
    to_dt(dt)[,
      do.call(paste, c(if (.unique) unique(.SD) else .SD, sep = sep)),
      .SDcols = admin_cols
    ]
  } else if (.unique) {
    unique(dt[[admin_cols]])
  } else {
    dt[[admin_cols]]
  }
}

#' Get the default sample pair for bootstrapping
#'
#' Get the default sample pair for bootstrapping doses.
#'
#' @inheritParams commonParams
#'
#' @return A named list where each name is a dose id and the corresponding value is "live_births".
#'
#' @export
#'
get_default_sample_pair <- function(dose_names = NULL, ri_data = NULL) {
  if (is.null(dose_names) & is.null(ri_data)) {
    abort_bad_arg(
      arg = "Either 'dose_names' or 'ri_data'",
      must = 'be provided'
    )
  }
  if (is.null(dose_names)) {
    rlang::warn(
      paste(
        "It is important to know that when 'sample_pair'/'dose_names isn't provided, doses data column names",
        "will be used to retrieve the dose names of the different vaccine to get the default sample pair",
        "(see documentation about sample_pair for more details). So make sure that in your doses",
        "data you only have dose columns (i.e OPV0, IPV1) and all/any subset of the following columns:",
        paste(pviem_env$col_map$non_dose_cols, collapse = ', ')
      ),
      'warn_sample_pair'
    )
    dose_names <- names(ri_data) %//% pviem_env$col_map$non_dose_cols
  }
  # rep(pviem_env$col_map$birth, length(dose_names)) |>
  #   as.list() |>
  #   stats::setNames(dose_names)
  # Faster than the above code
  sample_pair <- vector("list", length(dose_names))
  sample_pair[] <- list(pviem_env$col_map$birth)
  names(sample_pair) <- dose_names
  sample_pair
}

#' Check the type and properties of a variable
#'
#' @param x `[any]` The variable to check.
#' @param type `[character]` The expected type of the variable.
#' @param patt `[character(1)]` A regular expression pattern to match against.
#' @param check_fn `[function(1)]` A custom function to check the variable.
#' @param description `[character(1)]` A description of the checks being performed when using `patt` or `check_fn`.
#' @param nullable `[logical(1)]` A logical value indicating whether the variable can be NULL.
#' @param can_be_empty `[logical(1)]` A logical value indicating whether the variable can be empty.
#' @param allow.na `[logical(1)]` A logical value indicating whether NA values are allowed. When all is NA,
#' the variable is considered valid if `allow.na` is TRUE.
#' @param ignore.case `[logical(1)]` A logical value indicating whether to ignore case when matching when using `patt`.
#'
#' @return `[logical(1)|character(1)]` TRUE if the variable passes all checks, an error message otherwise.
#'
#' @keywords internal
#'
check_type <- function(
  x,
  type,
  patt = NULL,
  check_fn = NULL,
  description = NULL,
  nullable = FALSE,
  can_be_empty = FALSE,
  allow.na = FALSE,
  ignore.case = FALSE
) {
  msg <- NULL
  if (is.null(x)) {
    if (!isTRUE(nullable)) {
      msg <- "not be NULL"
    }
  } else {
    n <- length(x)
    skip_type_check <- FALSE
    msg <- if (n == 0) {
      if (!isTRUE(can_be_empty)) {
        "not be empty"
      }
    } else if (all(is.na(x))) {
      # to deal with logical type assignment
      skip_type_check <- TRUE
      "not contain NA"
    }
    if (!skip_type_check) {
      if (!inherits(x, type)) {
        must <- paste(type, collapse = "'/'")
        not <- paste(class(x), collapse = "'/'")
        msg <- c(msg, sprintf("be of type '%s'; not '%s'", must, not))
      } else if (n > 0) {
        msg <- if (!isTRUE(allow.na) && anyNA(x)) "not contain NA" # Updated
        x <- x[!is.na(x)]
        if (
          # length(x) > 0 &&
          is.function(check_fn) &&
            !isTRUE(check_fn(x)) || # Check function first
            !is.null(patt) &&
              !all(grepl(patt, x, perl = TRUE, ignore.case = isTRUE(ignore.case)))
        ) {
          msg <- c(msg, description)
        }
      }
    }
  }

  if (!is.null(msg)) {
    sprintf("must %s.", paste0(msg, collapse = " and should ")) # To be adjusted for more than 2 msg
  } else {
    TRUE
  }
}


#' Get a pattern by name
#'
#' @param name `[character(1)]` The name of the pattern to retrieve.
#' @param which `[character(1)]` The specific component to retrieve (e.g., "base", "regex", "description", "alias").
#' @param ... Additional arguments passed to the `[get_pattern()]`.
#' @param exact `[logical(1)]` If TRUE, returns an exact match wrapped between `^` and `$`.
#'
#' @return The requested pattern.
#'
#' @keywords internal
#'
get_pattern <- function(name, which = NULL, ..., exact = FALSE) {
  patt <- pviem_env$PATTERNS[[name]]
  if (is.null(which)) {
    if (is.function(patt$regex)) {
      patt$regex <- patt$regex(...)
      patt$description <- patt$description(...)
    }
  } else {
    if (which != 'base' && is.function(patt[[which]])) {
      patt <- patt[[which]](...)
    } else {
      patt <- patt[[which]]
    }
  }
  if (isTRUE(exact)) {
    if (is.null(which)) {
      if (!is.null(patt$regex)) {
        patt$regex <- sprintf("^(%s)$", patt$regex)
      }
    } else if (which == 'regex' && !is.null(patt)) {
      patt <- sprintf("^(%s)$", patt)
    }
  }
  patt
}

#' Create a pattern from a vector
#'
#' @param vec `[character]` A vector of strings to create a pattern from.
#' @param exact `[logical(1)]` If TRUE, returns an exact match pattern.
#'
#' @return A character string representing the pattern.
#'
#' @keywords internal
#'
make_pattern <- function(vec, exact = FALSE) {
  if (!is.null(vec)) {
    sprintf(if (isTRUE(exact)) "^(%s)$" else "%s", paste(unique(vec), collapse = "|"))
  }
}

#' Check if a value matches a pattern
#'
#' @param value `[character]` The value to check.
#' @param patt `[character]` The pattern to match against.
#' @param allow.na `[logical(1)]` If TRUE, removes NA values before checking.
#' @param ignore.case `[logical(1)]` If TRUE, ignores case when matching.
#'
#' @return `[logical(1)]` TRUE if the value matches the pattern, FALSE otherwise.
#'
#' @keywords internal
#'
check_pattern <- function(value, patt, allow.na = FALSE, ignore.case = FALSE) {
  all(isTRUE(allow.na) & is.na(value) | grepl(patt, value, perl = TRUE, ignore.case = ignore.case))
}


#' Create a self-contained test case object.
#'
#' @param input_data `[character(1) = any]` A named list of arguments for the function under test.
#' @param checks `[expression]` A list of unevaluated expressions to validate the output.
#' @param description `[character(1)]` A string describing the test case.
#' @param ... Additional named arguments for the function under test.
#'
#' @return A list object representing a test case.
#'
#' @keywords internal
#'
create_test_case <- function(input_data, checks, description = NULL, ...) {
  structure(
    list(
      input_data = c(input_data, list(...)),
      checks = checks,
      description = description
    ),
    class = "test_case"
  )
}

# #' Save data to .rds or .rda files
# #'
# #' @param data_vars A named list of variables to save.
# #' Might be a list of data frames for .rds files or a any other object for .rda files.
# #' @param out_folder The folder where the files will be saved.
# #' @param name The name of the file (without extension) for .rda files.
# #' @param ext The file extension to use (either ".rds" or ".rda").
# #'
# #' @return NULL
# #'
# #' @export
# #'
# save_data <- function(data_vars, out_folder, name = NULL, ext = c(".rds", ".rda")) {
#   ext <- match.arg(ext)
#   if (ext == ".rda" & (!is.character(name) | !nchar(name))) {
#     stop("Please provide a name for the .rda file.")
#   }
#   if (!(is.list(data_vars) & is.null(names(data_vars))) | is.data.frame(data_vars)) {
#     stop("data_vars must be a named list.")
#   }

#   get_path <- \(name) paste0(out_folder, name, ext)
#   invisible(
#     if (ext == ".rds") {
#       lapply(names(data_vars), \(name) {
#         saveRDS(data_vars[[name]], file = get_path(name))
#       })
#     } else {
#       save(list = names(data_vars), file = get_path(name), envir = data_vars)
#     }
#   )
# }
