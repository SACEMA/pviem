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

#' @title Configure column mappings
#' @description Configure column mappings for the data. This allows users to specify which
#' columns in their data correspond to the expected roles (e.g., year, month, live births).
#'
#' @param admin `[character]` Column(s) identifying administrative units (default "dist_code").
#' If multiple columns are provided, they  should be provided in order from the highest to the
#' lowest administrative level (e.g., c("admin0", "admin1", "admin2")). The combination of these
#' columns will be used to identify unique administrative units.
#' @param year `[character(1)]` Name of the year column (default "year")
#' @param month `[character(1)]` Name of the month column (default NULL)
#' @param birth `[character(1)]` Name of live births column (default "live_births")
#'
#' @return A named list of the column mappings that were set (invisible) keeping the unspecified
#' mappings as their default values. When no arguments are provided, all mappings are set to their
#' default values.
#'
#' @export
setup_pviem <- function(admin = "dist_code", year = "year", month = NULL, birth = "live_births") {
  unlockBinding("col_map", pviem_env)
  col_map <- list(
    admin = admin,
    year = year,
    month = month,
    birth = birth
  )
  # Validate
  validate_column_map(col_map)
  # Update the environment with the new mappings
  time_ <- unlist(col_map[c("year", "month")]) |> unname()
  id_cols <- c(col_map$admin, time_)
  ndc <- unlist(col_map) |> unname()
  pviem_env$col_map <- c(
    col_map,
    list(
      time = time_,
      id_cols = id_cols,
      non_dose_cols = ndc
    )
  )
  # Re-lock the environment to prevent accidental modifications
  lockBinding("col_map", pviem_env)

  invisible(pviem_env$col_map)
}

#' @title Validation column mapping
#' @description Validate the column mapping provided to `setup_pviem()`.
#' @param map `[list]` A list of column mappings to validate.
#' @return TRUE if the mapping is valid, an error message otherwise.
#' @keywords internal
validate_column_map <- function(map) {
  if (!rlang::is_empty(map)) {
    nullable_cols <- "month"
    if (any(map[setdiff(names(map), nullable_cols)] |> sapply(is.null))) {
      rlang::abort(
        sprintf(
          "All column mappings except '%s' must not be NULL.",
          paste(nullable_cols, collapse = "', '")
        ),
        class = 'pviem_bad_arg_error'
      )
    }
    map_non_null <- map[!sapply(map, is.null)]
    if (!all(sapply(map_non_null, is.character))) {
      rlang::abort("All column mapping must be character strings", class = 'pviem_bad_arg_error')
    }
    if (length(map$admin) < 1) {
      rlang::abort("'admin' must be at least one column name", class = 'pviem_bad_arg_error')
    }
    map_len <- sapply(map_non_null[setdiff(names(map_non_null), "admin")], length)
    if ((any(map_len != 1))) {
      rlang::abort(
        "All column names except 'admin' must be a single character string or NULL",
        class = 'pviem_bad_arg_error'
      )
    }
  }
  invisible(TRUE)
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
  rep("live_births", length(dose_names)) |>
    as.list() |>
    stats::setNames(dose_names)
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
