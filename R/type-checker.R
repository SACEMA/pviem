#' @title Check if an object meets the specified type requirements
#' @description Check if an object meets the specified type requirements defined in the BASE_TYPES
#' list. It dispatches to specific methods based on the type of the object being checked.
#' @param type `[list]` The type requirements, typically defined in the BASE_TYPES list.
#' @param x `[any]` The object to be checked.
#' @param ... Additional arguments that may be needed for specific type checks.
#' @param x_name `[character(1)]` An optional name for the object being checked, used in error
#' messages for clarity.
#' @param null.ok `[logical(1)]` Whether NULL values are acceptable. If TRUE, NULL values will pass the
#' check; if FALSE, NULL/empty values will fail the check.
#'
#' @return `[logical(1) | character | list]` Returns TRUE invisibly if the check passes, or a
#' character/list string with an error message(s) if the check fails.
#'
checker <- function(type, x, ..., x_name = NULL, null.ok = FALSE) {
  if (is.null(x)) {
    return(
      if (null.ok) {
        invisible(TRUE)
      } else {
        sprintf("%s must not be NULL.", x_name %||% "Argument")
      }
    )
  }
  UseMethod("checker")
}

# Default function
#' @rdname checker
#' @method checker default
#'
#' @export
#'
checker.default <- function(type, x, ...) {
  rlang::abort(
    c(
      "Unsupported type:",
      sprintf("No checker defined for this type: %s.", paste(class(type)[1], collapse = "/"))
    ),
    class = "pviem_checker_error"
  )
}

# Vector checkers
#' @rdname checker
#' @method checker vec
#'
#' @param check_fn A function to evaluate the check, typically a function from the checkmate package
#' like `checkmate::test_numeric` or `checkmate::test_character`, etc.
#' @param description `[character(1) | call]` A description of the check to be used in error messages.
#' This can be a character string or a call that will be evaluated to generate the description
#' dynamically based on the context of the check.
#' @param len `[integer(1)]` The expected length of the vector. If NULL, any length is accepted.
#' If n = 1, the check is for a scalar; if n > 1, the check is for a vector of that specific length.
#' @param .args `[list]` Additional arguments to be passed to the check function, which can override
#' the default arguments defined in the type's args. This allows for dynamic checks based on the
#' specific context in which the checker is called.
#' @param na.ok `[logical(1)]` Whether NA values are acceptable. If TRUE, NA values will be ignored
#' in the check; if FALSE, NA values will cause the check to fail.
#' @param is_base `[logical(1)]` Whether this is a base type check. This is used to determine how to
#' handle empty vectors and vectors that are all NA, as well as to adjust the error messages accordingly.
#'
#' @export
#'
checker.vec <- function(
  type,
  x,
  check_fn = checkmate::test_atomic_vector,
  ...,
  description = NULL,
  len = NULL,
  .args = NULL,
  x_name = NULL,
  na.ok = TRUE,
  is_base = TRUE
) {
  x_name <- x_name %||% "Argument"

  n <- length(x)
  len_ok <- is.null(len) || len == n
  na_ok <- na.ok || rlang::is_empty(x)

  # EMPTY CHECK AND ALL NA CHECK
  check <- if (is_base && (rlang::is_empty(x) || all(is.na(x)))) {
    is.logical(x) || check_fn(x, typed.missing = TRUE)
  } else {
    # NON-EMPTY CHECK AND NOT ALL NA CHECK
    do.call(check_fn, c(list(x), .args))
  }
  tryCatch(
    {
      size_type <- not <- ""
      if (is_base) {
        size_type <- if (is.null(len)) {
          "vector"
        } else if (len > 0) {
          sprintf("vector of length %d", len)
        } else {
          "empty vector"
        }
        not <- sprintf("; not %s", paste(class(x), collapse = "/"))
      }

      description <- eval(type$description %||% paste(c("a", size_type), collapse = " "))

      if (check && (!is_base || len_ok && na_ok)) {
        return(invisible(TRUE))
      }
      if (check) {
        if (len_ok) {
          return(sprintf("%s must not contain NA", x_name))
        }
        not <- sprintf("; not %s", if (n > 0) sprintf("of length %d", n) else "empty")
      }
    },
    error = function(e) {
      rlang::abort(
        class = "pviem_internal_error",
        message = c(
          "Internal error:",
          "x" = e$message,
          "i" = "external_args must be provided when type$args is a call.",
          "i" = "Please report this to the package developers."
        )
      )
    }
  )
  sprintf("%s must %s%s", x_name, description, not)
}

#' @rdname checker
#' @method checker num
#'
#' @export
#'
checker.num <- function(
  type,
  x,
  ...,
  is_base = TRUE
) {
  NextMethod(check_fn = checkmate::test_numeric)
}

#' @rdname checker
#' @method checker int
#'
#' @export
#'
checker.int <- function(
  type,
  x,
  ...,
  is_base = TRUE
) {
  NextMethod(check_fn = checkmate::test_integerish)
}

#' @rdname checker
#' @method checker chr
#'
#' @param factor.ok `[logical(1)]` Whether to allow factors. If TRUE, factors will be converted to characters
#' before the check; if FALSE, factors will be treated as their underlying original type (e.g., integer) and
#' will not pass the check if they are not character vectors. This is used to provide flexibility in how
#' factors are handled in character checks, depending on the specific requirements of the check being performed.
#'
#' @export
#'
checker.chr <- function(
  type,
  x,
  ...,
  factor.ok = TRUE,
  is_base = TRUE
) {
  NextMethod(x = .unfactor(x, convert = !factor.ok), check_fn = checkmate::test_character)
}

#' @rdname checker
#' @method checker subset
#'
#' @param set `[atomic]` The set of allowed values for the subset check. This is used to dynamically
#' substitute into the type's args and description to ensure that the error messages accurately reflect
#' the specific requirements of the check based on the provided set of allowed values.
#' @param base `[character(1)]` The base type of the subset, either "chr" or "int". This is used to determine
#' which base type checker to call before performing the subset check, ensuring that the input is of the
#' correct type before checking if it is a subset of the specified set of allowed values.
#'
#' @export
#'
checker.subset <- function(
  type,
  x,
  set,
  ...,
  base = c("chr", "int"),
  .args = NULL
) {
  base_check <- checker(type$base[[match.arg(base)]], x, ...)
  if (!isTRUE(base_check)) {
    return(base_check)
  }
  type$description <- eval(type$description)
  NextMethod(
    type = type,
    check_fn = checkmate::test_subset,
    x = x[!is.na(x)],
    .args = c(list(choices = set), .args),
    is_base = FALSE
  )
}

#' @rdname checker
#' @method checker pattern
#'
#' @param pattern,fixed `[character(1)]` The regex pattern or fixed string that the input should match. This is
#'  used to dynamically substitute into the type's args and description to ensure that the error messages
#' accurately reflect the specific requirements of the check based on the provided pattern or fixed string.
#' @param ignore.case `[logical(1)]` Whether to ignore case when matching the pattern or fixed string.
#'
#' @export
#'
checker.pattern <- function(
  type,
  x,
  ...,
  pattern = NULL,
  fixed = NULL,
  ignore.case = FALSE,
  .args = NULL
) {
  base_check <- checker(type$base[['chr']], x, ...)
  if (!isTRUE(base_check)) {
    return(base_check)
  }
  type$description <- eval(type$description)
  NextMethod(
    type = type,
    check_fn = checkmate::test_character,
    x = x[!is.na(x)],
    .args = c(list(pattern = pattern, fixed = fixed, ignore.case = ignore.case), .args),
    is_base = FALSE
  )
}

# List checker
#' @rdname checker
#' @method checker list_
#'
#' @param empty.ok `[logical(1)]` Whether an empty/data.frame is acceptable. If TRUE, an empty list will pass the
#' check; if FALSE, an empty list will fail the check.
#'
#' @export
#'
checker.list_ <- function(
  type,
  x,
  ...,
  .args = NULL,
  x_name = NULL,
  empty.ok = TRUE
) {
  x_name <- x_name %||% "Argument"
  if (do.call(checkmate::test_list, c(list(x), .args))) {
    if (empty.ok || !rlang::is_empty(x)) {
      return(invisible(TRUE))
    }
    return(sprintf("%s must not be empty.", x_name))
  }
  sprintf("%s must %s", x_name, type$description)
}

# data.frame checker
#' @rdname checker
#' @method checker df
#'
#' @export
#'
checker.df <- function(
  type,
  x,
  ...,
  description = NULL,
  reqs = NULL,
  .args = NULL,
  x_name = NULL,
  empty.ok = TRUE
) {
  x_name <- x_name %||% "Argument"
  if (do.call(checkmate::test_data_frame, c(list(x), .args))) {
    if (rlang::is_empty(x)) {
      if (empty.ok) {
        return(invisible(TRUE))
      }
      return(sprintf("%s must not be empty.", x_name))
    }
    NextMethod(is_df = TRUE)
  } else {
    sprintf("%s must %s.", x_name, type$description)
  }
}

# dict checker
#' @rdname checker
#' @method checker dict
#'
#' @param reqs `[list<list>]` Type requirements for the names and values of the dictionary.
#' This is passed to the checker function for validating the names and values of the list when
#' the type is 'dict'. It allows for flexible checks on the names and values, such as ensuring
#' they are unique, non-empty, or match a specific pattern, depending on the requirements of the
#' dictionary being validated.
#'
#' It should contain all the necessary information for the checker function to perform the
#' validation, such as the type object as from BASE_TYPES, any additional arguments needed for
#' the check.
#'
#' @param is_df `[logical(1)]` Whether the input is a data.frame. This is used to bypass the initial
#' list check and to adjust the error messages to refer to columns instead of names when the input
#' is a data.frame. If TRUE, the checker will validate the column names and values of the data.frame
#' according to the specified requirements in `reqs`. If FALSE, it will validate the names and values
#' of a regular list.
#'
#' @param partial `[logical(1)]` Whether to allow partial matching of names in the dictionary. If TRUE,
#' the checker will ignore any names in the input that are not specified in the `reqs`.
#'
#' @details
#'
#' Each element of the `reqs` list should be a list with the following structure:
#'
#' - `names`: `[character]` Subset of names in the dictionary to which the requirement applies.
#' If NULL, the requirement applies to all names in the dictionary that are not included in any
#' other requirement. If there are multiple requirements with NULL names, an error is raised since
#' it would be ambiguous which requirement applies to names that are not included in any other
#' requirement.
#' - `name_type`: `[list]` Type requirements for the names of the specified subset of the dictionary.
#' - `value_type`: `[list]` Type requirements for the values of the specified subset of the dictionary.
#' - `required`: `[logical(1) | character]` Whether the specified subset of names is required. If TRUE,
#' or `NULL` (not provided), the names specified in `names` must be present in the dictionary. If a
#' character vector, the names specified in the vector must be present in the dictionary. This is used
#' to ensure that certain required names are included in the dictionary, and can be used in conjunction
#' with the `names` field to specify which
#'
#' @export
#'
checker.dict <- function(
  type,
  x,
  ...,
  reqs = NULL,
  x_name = NULL,
  .args = NULL,
  is_df = FALSE,
  partial = FALSE
) {
  checks <- if (is_df) TRUE else NextMethod(.args = c(list(names = 'unique'), .args))
  name_check <- value_check <- TRUE

  if (isTRUE(checks) && !rlang::is_empty(reqs)) {
    checks <- NULL
    tag <- if (is_df) "columns" else "names"

    #-- PREPARE REQS --#

    # Identify reqs which apply to everything else in x
    rridx <- which(vapply(reqs, \(req) is.null(req$names), logical(1))) # Reqs for the rest
    # Update reqs names to ensure that all required names are included in the names of the reqs
    reqs <- lapply(reqs, \(req) {
      if (is.character(req$required)) {
        req$names <- union(req$names, req$required)
      }
      req
    })
    # Retrieve all names
    names_ <- unlist(lapply(reqs, \(req) req$names))
    # Retrieve the input names
    in_names <- names(x) # All names in the input
    # Check if there are not more than one req with NULL names, and if there is one, update
    # its names to include all names that are not included in any other req, as well as any
    # required names
    if (length(rridx)) {
      if (length(rridx) > 1) {
        rlang::abort(
          class = "pviem_internal_error",
          message = c(
            "Internal error:",
            "x" = "Some reqs have NULL names, but is_df is FALSE.",
            "i" = "Please report this to the package developers."
          )
        )
      }
      rridx_names <- union(reqs[[rridx]]$names, setdiff(in_names, names_))
      if (length(rridx_names)) {
        reqs[[rridx]]$names <- rridx_names
        # print(names(reqs[[rridx]]))
        # stop()
        names_ <- union(names_, rridx_names)
      } else {
        reqs[[rridx]] <- NULL
      }
    }
    req_names <- unlist(lapply(
      reqs,
      \(req) {
        if (!isFALSE(req$required)) {
          if (is.character(req$required)) req$required else req$names
        }
      }
    )) # All required names

    #-- CHECK FOR UNRECOGNIZED NAMES IN THE INPUT --#

    missing_names <- setdiff(req_names, in_names)
    if (length(missing_names)) {
      checks <- c(
        checks,
        list(missing = sprintf("Missing required %s: %s.", tag, paste(missing_names, collapse = ", ")))
      )
    }
    if (!partial) {
      unknown_names <- setdiff(in_names, names_)
      if (length(unknown_names)) {
        checks <- c(
          checks,
          list(unknown = sprintf("Unrecognized %s: %s.", tag, paste(unknown_names, collapse = ", ")))
        )
      }
    }
    # Update names_ to only include names that are present in the input
    names_ <- intersect(names_, in_names)

    #-- CHECK FOR PROBLEMS IN THE INPUT --#

    checks_ <- lapply(reqs, \(req) {
      check <- NULL
      x_names <- intersect(req$names, in_names)
      if (length(x_names)) {
        name_type <- req$name_type
        value_type <- req$value_type

        if (!is.null(name_type)) {
          name_type$x_name <- sprintf(
            "%same(s) [%s]",
            if (is_df) "Column n" else "N",
            .truncate(x_names, n = 10, enclose = TRUE)
          )

          name_check <- do.call(checker, c(list(x = x_names), name_type))
          if (!isTRUE(name_check)) {
            check <- c(check, name = name_check)
          }
        }
        if (!is.null(value_type)) {
          value_type$x_name <- ""
          value_check <- sapply(
            x[x_names],
            \(value) do.call(checker, c(list(x = value), value_type)),
            simplify = FALSE
          )
          invalid_idx <- vapply(value_check, is.character, logical(1)) |> which()
          if (length(invalid_idx)) {
            vx_name <- sprintf(
              "Values of the %s(s) [%s]",
              if (!is_df) "name" else "column",
              .truncate(x_names[invalid_idx], n = 10, enclose = TRUE)
            )
            check <- c(check, value = sprintf("%s%s", vx_name, value_check[[invalid_idx[1]]]))
          }
        }
      }
      check
    }) |>
      Filter(Negate(is.null), x = _)
    # If there are any checks, add them to the main checks list
    checks <- c(checks, checks_)
  }

  #-- FINAL VERDICT --#
  if (rlang::is_empty(checks) || isTRUE(checks)) {
    return(invisible(TRUE))
  }
  # if (is.list(checks)) {
  #   checks <- c(
  #     list(
  #       sprintf("Problem with the %s '%s':", if (is_df) "data frame" else "list", x_name %||% "input")
  #     ),
  #     checks
  #   )
  # }
  checks
}

#' @rdname checker
#' @method checker custom
#'
#' @export
#'
checker.custom <- function(type, x, base, ..., .args = NULL) {
  base_check <- checker(base, x, ...)
  if (!isTRUE(base_check)) {
    return(base_check)
  }
  NextMethod(x = x[!is.na(x)], is_base = FALSE)
}

# # Make reqs
# make_reqs <- function(type, ...) {
#   reqs <- list(...)
#   if (!is.null(type$args)) {
#     reqs[names(type$args)] <- type$args
#   }
#   reqs
# }
