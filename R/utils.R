#' Check if a vector (of integer) contains consecutive values
#'
#' @param x `[numeric]` A numeric vector
#'
#' @return `[logical(1)]` `TRUE` if the values are consecutive; `FALSE` otherwise.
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
#'
`%n%` <- function(a, b) {
  intersect(a, b)
}
#' Union operator
#' @param a `[any]` A vector
#' @param b `[any]` A vector
#' @return The union of `a` and `b`
#'
#' @keywords internal
#'
`%u%` <- function(a, b) {
  union(a, b)
}
#' Diff operator
#' @param a `[any]` A vector
#' @param b `[any]` A vector
#' @return The difference of `a` and `b` (i.e., elements in `a` not in `b`)
#'
#' @keywords internal
#'
`%//%` <- function(a, b) {
  setdiff(a, b)
}

#' @title Get function formal arguments
#' @description Get the formal arguments of a function, excluding `...`.
#'
#' @param fun `[function(1)]` A function to get the formal arguments from.
#' @return A character vector of the formal argument names, excluding `...`.
#'
#' @keywords internal
#'
.formal_args <- function(fun) {
  rlang::fn_fmls_names(fun) |> setdiff("...")
}

#' @title Truncate vector
#' @description Truncate a vector to a specified number of elements for concise printing.
#' @param x `[vector]` A vector to be truncated.
#' @param n `[numeric(1)]` The maximum number of elements to display before truncation (default is 5).
#' @param enclose `[logical(1)]` Whether to enclose each element in single quotes (default is FALSE).
#' @return `[character(1)]` A string representation of the truncated vector.
#'
#' @keywords internal
#'
.truncate <- function(x, n = 5, enclose = FALSE) {
  .trunc <- ""
  if (length(x) > n) {
    x <- x[1:n]
    .trunc <- ", ..."
  }
  if (enclose) {
    sprintf("'%s'%s", paste(x, collapse = "', '"), .trunc)
  } else {
    sprintf("%s%s", paste(x, collapse = ", "), .trunc)
  }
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
#'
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
#' @param dt `[data.frame]` A data.frame containing the administrative columns.
#' @param admin_cols `[character]` A vector of column names to join (default to all admin columns set in
#' [config_pviem()]).
#' @param sep `[character(1)]` A separator to use when joining the columns (default is `r pviem_env$ADMIN_SEP`).
#' @param .unique `[logical(1)]` If TRUE, only unique combinations of the admin columns will be joined
#' (default is FALSE).
#' @return A character vector representing the unique identifier for each row.
#'
#' @keywords internal
#'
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

#' @title Get the default sample pair for ratio computation
#' @description Create a named list mapping dose to the denominator for dose ratio computation.
#'
#' @inheritParams commonParamsImpute
#' @inheritParams commonParams
#' @param dose_names `[character]` Character vector of dose names.
#'
#' @return `[list(dose = birth column)]` A named list where each name is a dose id and the value
#' is the birth column defined in [config_pviem()]. The function returns the mapping only for dose
#' columns which contain missing values in `ri_data` (dose columns to be imputed) among the dose
#' columns `dose_names` if provided otherwise among all dose columns. If none of the dose columns
#' contain missing values, the function returns an empty list.
#'
#' @details
#' The default sample pair is determined based on the `dose_names` argument if provided, otherwise
#' it is determined based on the column names in `ri_data`. When using `ri_data` to determine the
#' default sample pair, it is recommended to validate it (`ri_data`) through [validate_ri_data()]
#' or [validate_all_data()] if not done yet to avoid potential issues with missing or misnamed
#' columns. This is because the function assumes that `ri_data` contains only dose columns (as
#' defined in the vaccination schedule data) and admin + time + birth columns (as defined in
#' [config_pviem()] by `admin`, `year`, `month` if `monthly = TRUE` and `birth`).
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
#' # Each dose column with missing values is paired with the birth column
#' get_default_sample_pair(dummy_yearly_ri_data)
#'
#' # Restrict the pairs to some doses
#' get_default_sample_pair(dummy_yearly_ri_data, dose_names = c("IPV1", "IPV2"))
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
#' }
#'
#' @seealso [impute_missing_doses()], [validate_ri_data()], [compute_immunity_samples()],
#' [config_pviem()]
#'
#' @export
#'
get_default_sample_pair <- function(ri_data, ..., dose_names = NULL) {
  abort_unused_args()

  # FIXME: ri_data is now required and comes to the front of the arg list (Not backward compatible)
  if (!missing(ri_data) && is.character(ri_data)) {
    lifecycle::deprecate_warn(
      when = "0.2.0",
      what = "get_default_sample_pair(dose_names = 'is now a named argument')", # What is deprecated
      details = "The first positional argument is now reserved for 'ri_data'." # What to use instead
      # details = "Please pass 'ri_data' as the first positional or named argument as it is now required." # What to use instead
    )
    # Swap them back internally to handle the legacy call (For backward compatibility)
    dose_names <- ri_data
    ri_data <- if (...length() > 0) ..1 else NULL
  }
  if (is.null(dose_names) && (missing(ri_data) || is.null(ri_data))) {
    abort_bad_arg(arg = "At least 'ri_data'", must = 'be provided')
  } else if (is.null(dose_names)) {
    dose_names <- names(ri_data)
  }

  dose_names <- dose_names %//% pviem_env$col_map$non_dose_cols
  if (!(missing(ri_data) || is.null(ri_data))) {
    dose_names <- to_dt(ri_data)[, dose_names, with = FALSE][, names(.SD), .SDcols = anyNA] # Old data.table syntax
    # dose_names <- to_dt(ri_data)[, ..dose_names][, names(.SD), .SDcols = anyNA] # More modern data.table syntax
  }
  n <- length(dose_names)
  sample_pair <- vector("list", n)
  if (n) {
    sample_pair[] <- list(pviem_env$col_map$birth)
    names(sample_pair) <- dose_names
  }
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
#' @param ... Additional arguments passed to the pattern regex and/or description in case they are functions.
#' @param exact `[logical(1)]` If TRUE, returns an exact match wrapped between `^` and `$`.
#'
#' @return The requested pattern.
#'
#' @keywords internal
#'
get_pattern <- function(name, which = NULL, ..., exact = FALSE) {
  patt <- pviem_env$TYPES[[name]]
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
