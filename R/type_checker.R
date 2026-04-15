# # Constants and environments that other files need

# BASE_TYPES <- list(
#   # Base types
#   vec = list(
#     description = quote(sprintf("a %s", size_type))
#   ),
#   num = list(
#     parent = 'vec',
#     description = quote(sprintf("a numeric %s", size_type))
#   ),
#   int = list(
#     parent = 'vec',
#     description = quote(sprintf("an integer %s", size_type))
#   ),
#   chr = list(
#     parent = 'vec',
#     description = quote(sprintf("a character %s", size_type))
#   ),
#   list_ = list(
#     description = "a list"
#   ),
#   df = list(
#     parent = 'dict',
#     description = "a data.frame"
#   ),

#   # Composite types
#   dict = list(
#     parent = "list_",
#     args = list(names = 'unique'),
#     description = "a dictionary-like list"
#   ),
#   subset = list(
#     parent = 'vec',
#     args = quote(list(choices = unique(set))),
#     description = quote(sprintf("a subset of {%s}", paste(unique(set), collapse = ", ")))
#   ),
#   pattern = list(
#     parent = 'chr',
#     args = quote(list(pattern = pattern)),
#     description = quote(sprintf(
#       "%s %s",
#       description,
#       if (!exists("patt_desc") || is.null(patt_desc)) {
#         sprintf("matching the regex pattern '%s'", pattern)
#       } else {
#         patt_desc
#       }
#     ))
#   )
# )

# BASE_TYPES <- sapply(
#   names(BASE_TYPES),
#   \(type) {
#     type_info <- BASE_TYPES[[type]]
#     .class <- type
#     if (!is.null(type_info$parent)) {
#       parent_info <- BASE_TYPES[[type_info$parent]]
#       if (is.call(type_info$description)) {
#         type_info$description <- do.call(
#           "substitute",
#           list(type_info$description, list(description = parent_info$description))
#         )
#       }
#       .class <- c(.class, type_info$parent, parent_info$parent)
#       type_info$parent <- NULL
#     }
#     class(type_info) <- .class
#     type_info
#   },
#   USE.NAMES = TRUE
# )

# # # Custom types specific to pviem
# # TYPES <- list(
# # proba = list(
# #   parent = "num",
# #   args = list(lower = 0, upper = 1),
# #   description = quote(sprintf("%s between 0 and 1", description))
# # ),
# # compact = list(
# #   parent = "chr",
# #   args = list(pattern = "^\\S+$"),
# #   description = quote(sprintf("%s with no whitespace", description))
# # ),
# # # serotype = list(
# # #   parent = "chr",
# # #   args = list(pattern = "^\\S+$"),
# # #   description = quote(sprintf("%s with no whitespace", description))
# # # ),
# # # vaccine = list(
# # #   parent = "chr",
# # #   args = list(pattern = "^\\S+$"),
# # #   description = quote(sprintf("%s with no whitespace", description)) #,
# # #   # alias = quote(paste(unique(vaccine), collapse = "|"))
# # # ),
# # vax_type = list(
# #   parent = "chr",
# #   args = list(pattern = quote(sprintf("^\\S*(?:%s)\\S*$", paste(unique(vaccine), collapse = "|")))),
# #   description = quote(sprintf(
# #     paste(
# #       "%s matching <prefix><vaccine><suffix> pattern with no whitespace where <vaccine> is one of [%s].",
# #       "<prefix> and <suffix> can be empty or any valid string without whitespace.",
# #       "i.e. tOPV and mOPV1 are valid OPV vaccine types while IPV is a valid IPV vaccine type"
# #     ),
# #     description,
# #     paste(unique(vaccine), collapse = ", ")
# #   ))
# # ),
# # dose_num = list(
# #   parent = "int",
# #   args = list(lower = 0, upper = 9), # Assuming dose numbers are single-digit positive integers; adjust if needed
# #   description = quote(sprintf(
# #     paste(
# #       "%s of a single-digit positive integer (means between 0 and 9).",
# #       "This assumes that it is unlikely that a vaccine could have more than 9 doses."
# #     ),
# #     description
# #   ))
# #   # TODO: Change stringi::stri_extract_last_charclass to stringi::stri_extract_last_regex in the code
# #   # in case the dose number can be more than one digit in the future, and update the regex accordingly
# #   # regex = "\\p{N}", # equivalent to "\\d" but also matches other unicode digits, in case dose number
# #   # includes non-ASCII digits in the future
# # ),
# # dose = list(
# #   parent = "chr",
# #   args = list(pattern = quote(sprintf("(%s)\\d", paste(unique(vaccine), collapse = "|")))),
# #   description = quote(sprintf(
# #     paste(
# #       "%s matching <vaccine><dose_num> pattern with <vaccine>, one of [%s].",
# #       "<dose_num> is a positive one digit integer indicating the dose number"
# #     ),
# #     description,
# #     paste(unique(vaccine), collapse = ", ")
# #   ))
# # ),
# # age_unit = list(
# #   parent = "chr",
# #   args = list(pattern = "week|month|year", ignore.case = TRUE),
# #   description = quote(sprintf(
# #     "%s of either week, month, or year; case insensitive",
# #     description
# #   ))
# # ),
# # efficacy = list(
# #   parent = "chr",
# #   args = list(pattern = paste(pviem_env$EFFICACY_TYPE_PATT, collapse = "|"), ignore.case = TRUE),
# #   description = quote(sprintf(
# #     paste(
# #       "%s of either n-doses or per-dose; the dash (-) may be any non-word character",
# #       "(e.g., space, _, ~); case insensitive"
# #     ),
# #     description
# #   ))
# # )

# set_type <- function(name, type, ..., args = NULL, description = NULL) {
#   base_type <- BASE_TYPES[[type]]
#   return(structure(c(base_type, list(...)), class = c(name, class(base_type))))
# }

# get_type <- function(name) {
#   return(BASE_TYPES[[name]])
# }

# # Generic
# #' @title Check if an object meets the specified type requirements
# #' @description Check if an object meets the specified type requirements defined in the BASE_TYPES
# #' list. It dispatches to specific methods based on the type of the object being checked.
# #' @param type `[list]` The type requirements, typically defined in the BASE_TYPES list.
# #' @param x `[any]` The object to be checked.
# #' @param ... Additional arguments that may be needed for specific type checks.
# #' @param x_name `[character(1)]` An optional name for the object being checked, used in error
# #' messages for clarity.
# #' @param null.ok,empty.ok `[logical(1)]` Whether NULL/empty values are acceptable. If TRUE, NULL/empty
# #' values will pass the check; if FALSE, NULL and empty values will fail the check. This is checked at
# #' the generic level to ensure that it applies to all types, and allows for consistent handling of
# #' NULL/empty values across different type checks.
# #'
# #' @return `[logical(1) | character(1)]` Returns TRUE invisibly if the check passes, or a
# #' character string with an error message if the check fails.
# #'
# checker <- function(type, x, ..., x_name = NULL, null.ok = FALSE, empty.ok = TRUE) {
#   if (is.null(x)) {
#     return(
#       if (null.ok) {
#         invisible(TRUE)
#       } else {
#         sprintf("%s must not be NULL.", x_name %||% "Argument")
#       }
#     )
#   }
#   if (!empty.ok && rlang::is_empty(x)) {
#     return(sprintf("%s must not be empty.", x_name %||% "Argument"))
#   }
#   UseMethod("checker")
# }

# # Default function
# #' @rdname checker
# #' @method checker default
# #'
# #' @export
# #'
# checker.default <- function(type, x, ...) {
#   rlang::abort(
#     c(
#       "Unsupported type:",
#       sprintf("No checker defined for this type: %s.", paste(class(type)[1], collapse = "/"))
#     ),
#     class = "pviem_checker_error"
#   )
# }

# # Vector checkers
# #' @rdname checker
# #' @method checker vec
# #'
# #' @param check_fn A function to evaluate the check, typically a function from the checkmate package
# #' like `checkmate::test_numeric` or `checkmate::test_character`, etc.
# #' @param n `[integer(1)]` The expected length of the vector. If NULL, any length is accepted.
# #' If n = 1, the check is for a scalar; if n > 1, the check is for a vector of that specific length.
# #' @param .args `[list]` Additional arguments to be passed to the check function, which can override
# #' the default arguments defined in the type's args. This allows for dynamic checks based on the
# #' specific context in which the checker is called.
# #' @param external_args `[list]` Arguments that can be substituted into the type's args and
# #' description if they are quoted expressions. This is useful for cases where the check's
# #' requirements depend on external parameters (e.g., the set of allowed values for a subset check).
# #' @param na.ok `[logical(1)]` Whether NA values are acceptable. If TRUE, NA values will be ignored
# #' in the check; if FALSE, NA values will cause the check to fail.
# #'
# #' @export
# #'
# checker.vec <- function(
#   type,
#   x,
#   check_fn,
#   ...,
#   n = NULL,
#   .args = NULL,
#   external_args = NULL,
#   na.ok = TRUE,
#   x_name = NULL
# ) {
#   size_type <- if (is.null(n)) {
#     "vector"
#   } else if (n > 1) {
#     sprintf("vector of length %d", n)
#   } else {
#     "scalar"
#   }
#   # Must be a an atomic vector
#   check <- if (!checkmate::test_atomic_vector(x)) {
#     sprintf("a %s; not %s", size_type, paste(class(x), collapse = "/"))
#   } else {
#     x_ <- x
#     if (anyNA(x)) {
#       if (!na.ok) {
#         size_type <- sprintf("%s without NA", size_type)
#       }
#       x_ <- x[!is.na(x)]
#     }
#     tryCatch(
#       {
#         # Substitute external_args into type$args
#         if (is.call(type$args)) {
#           type$args <- eval(do.call("substitute", list(type$args, external_args %||% list())))
#         }
#         # Substitute external_args into type$description
#         if (is.call(type$description)) {
#           type$description <- eval(do.call(
#             "substitute",
#             list(type$description, c(list(size_type = size_type), external_args))
#           ))
#         }
#         if (!is.null(.args)) {
#           type$args[names(.args)] <- .args
#         }
#       },
#       error = function(e) {
#         rlang::abort(
#           class = "pviem_internal_error",
#           message = c(
#             "Internal error:",
#             "x" = e$message,
#             "i" = "external_args must be provided when type$args is a call.",
#             "i" = "Please report this to the package developers."
#           )
#         )
#       }
#     )
#     if ((na.ok || length(x_) == length(x)) && do.call(check_fn, c(list(x_), type$args))) {
#       return(invisible(TRUE))
#     }
#     type$description
#   }
#   sprintf("%s must be %s", x_name %||% "Argument", check)
# }

# #' @rdname checker
# #' @method checker num
# #'
# #' @export
# #'
# checker.num <- function(type, x, ...) {
#   NextMethod(check_fn = checkmate::test_numeric)
# }

# #' @rdname checker
# #' @method checker int
# #'
# #' @export
# #'
# checker.int <- function(type, x, ...) {
#   NextMethod(check_fn = checkmate::test_integerish)
# }

# #' @rdname checker
# #' @method checker chr
# #'
# #' @export
# #'
# checker.chr <- function(type, x, ...) {
#   NextMethod(check_fn = checkmate::test_character)
# }

# #' @rdname checker
# #' @method checker subset
# #'
# #' @param set `[atomic]` The set of allowed values for the subset check. This is used to dynamically
# #' substitute into the type's args and description to ensure that the error messages accurately reflect
# #' the specific requirements of the check based on the provided set of allowed values.
# #'
# #' @export
# #'
# checker.subset <- function(type, x, set, ...) {
#   NextMethod(check_fn = checkmate::test_subset, external_args = list(set = set))
# }

# #' @rdname checker
# #' @method checker pattern
# #'
# #' @param pattern `[character(1)]` The regex pattern that the string must match. This is used to
# #' dynamically substitute into the type's args and description to ensure that the error messages
# #' accurately reflect the specific requirements of the check based on the provided regex pattern.
# #' @param patt_desc `[character(1)]` An optional description of the pattern to be used in error
# #' messages. If NULL, the default description will indicate that the string must match the provided
# #' regex pattern. This allows for more user-friendly error messages when the regex pattern is
# #' complex or not easily interpretable by users.
# #'
# #' @export
# #'
# checker.pattern <- function(type, x, pattern, ..., patt_desc = NULL) {
#   NextMethod(
#     external_args = list(pattern = pattern, patt_desc = patt_desc)
#   )
# }

# # List checker
# #' @rdname checker
# #' @method checker list_
# #'
# #' @export
# #'
# checker.list_ <- function(type, x, ..., .args = NULL, x_name = NULL) {
#   if (!is.null(.args)) {
#     type$args[names(.args)] <- .args
#   }
#   if (do.call(checkmate::test_list, c(list(x), type$args))) {
#     return(invisible(TRUE))
#   }
#   sprintf("%s must be %s", x_name %||% "Argument", type$description)
# }

# # # dict checker
# # #' @rdname checker
# # #' @method checker dict
# # #'
# # #' @param name_type,value_type `[list]` Type requirements for the names and values of the
# # #' dictionary. This is passed to the checker function for validating the names and values
# # #' of the list when the type is 'dict'. It allows for flexible checks on the names and values,
# # #' such as ensuring they are unique, non-empty, or match a specific pattern, depending on the
# # #' requirements of the dictionary being validated.
# # #'
# # #' It should contain all the necessary information for the checker function to perform the validation
# # #' , such as the type object as from BASE_TYPES, any additional arguments needed for the check.
# # #'
# # checker.dict <- function(type, x, ..., name_type = NULL, value_type = NULL, is_df = FALSE, x_name = NULL) {
# #   check <- if (is_df) TRUE else NextMethod()
# #   name_check <- value_check <- TRUE

# #   if (isTRUE(check)) {
# #     check <- NULL
# #     if (!is.null(name_type)) {
# #       if (!is_df) {
# #         name_type$x_name <- paste0("Names of the", sprintf(" '%s'", x_name), " list")
# #       } else if (is.null(name_type$x_name)) {
# #         name_type$x_name <- paste0("Column names of the", sprintf(" '%s'", x_name), " data.frame")
# #       }
# #       name_check <- do.call(checker, c(list(x = names(x)), name_type))
# #       if (is.character(name_check)) {
# #         check <- c("x" = name_check)
# #       }
# #     }
# #     if (!is.null(value_type)) {
# #       if (!is_df) {
# #         value_type$x_name <- paste0("Values of the", sprintf(" '%s'", x_name), " list")
# #       }
# #       value_check <- sapply(x, \(value) {
# #         do.call(checker, c(list(x = value), value_type))
# #       }) |>
# #         Filter(is.character, x = _)
# #       if (length(value_check) > 0) {
# #         check <- c(
# #           check,
# #           "x" = value_check[[1]],
# #           "i" = sprintf("Problematic value for: %s.", paste(names(value_check), collapse = ", "))
# #         )
# #       }
# #     }
# #     if (is.null(check)) {
# #       return(invisible(TRUE))
# #     }
# #   }
# #   check
# # }

# # dict checker
# #' @rdname checker
# #' @method checker dict
# #'
# #' @param reqs `[list<list>]` Type requirements for the names and values of the dictionary.
# #' This is passed to the checker function for validating the names and values of the list when
# #' the type is 'dict'. It allows for flexible checks on the names and values, such as ensuring
# #' they are unique, non-empty, or match a specific pattern, depending on the requirements of the
# #' dictionary being validated.
# #'
# #' It should contain all the necessary information for the checker function to perform the
# #' validation, such as the type object as from BASE_TYPES, any additional arguments needed for
# #' the check.
# #'
# #' @param is_df `[logical(1)]` Whether the input is a data.frame. This is used to bypass the initial
# #' list check and to adjust the error messages to refer to columns instead of names when the input
# #' is a data.frame. If TRUE, the checker will validate the column names and values of the data.frame
# #' according to the specified requirements in `reqs`. If FALSE, it will validate the names and values
# #' of a regular list.
# #'
# #' @param partial `[logical(1)]` Whether to allow partial matching of names in the dictionary. If TRUE,
# #' the checker will ignore any names in the input that are not specified in the `reqs`.
# #'
# #' @details
# #'
# #' Each element of the `reqs` list should be a list with the following structure:
# #'
# #' - `names`: `[character]` Subset of names in the dictionary to which the requirement applies.
# #' If NULL, the requirement applies to all names in the dictionary that are not included in any
# #' other requirement. If there are multiple requirements with NULL names, an error is raised since
# #' it would be ambiguous which requirement applies to names that are not included in any other
# #' requirement.
# #' - `name_type`: `[list]` Type requirements for the names of the specified subset of the dictionary.
# #' - `value_type`: `[list]` Type requirements for the values of the specified subset of the dictionary.
# #' - `required`: `[logical(1) | character]` Whether the specified subset of names is required. If TRUE,
# #' or `NULL` (not provided), the names specified in `names` must be present in the dictionary. If a
# #' character vector, the names specified in the vector must be present in the dictionary. This is used
# #' to ensure that certain required names are included in the dictionary, and can be used in conjunction
# #' with the `names` field to specify which
# #'
# #' @export
# #'
# checker.dict <- function(
#   type,
#   x,
#   ...,
#   reqs = NULL,
#   is_df = FALSE,
#   partial = FALSE,
#   x_name = NULL
# ) {
#   checks <- if (is_df) TRUE else NextMethod()
#   name_check <- value_check <- TRUE

#   # stop(checks)
#   if (isTRUE(checks) && !rlang::is_empty(reqs)) {
#     checks <- NULL
#     tag <- if (is_df) "columns" else "names"

#     #-- PREPARE REQS --#

#     # Identify reqs which apply to everything else in x
#     rridx <- which(vapply(reqs, \(req) is.null(req$names), logical(1))) # Reqs for the rest
#     # Update reqs names to ensure that all required names are included in the names of the reqs
#     reqs <- lapply(reqs, \(req) {
#       if (is.character(req$required)) {
#         req$names <- union(req$names, req$required)
#       }
#       req
#     })
#     # Retrieve all names
#     names_ <- unlist(lapply(reqs, \(req) req$names))
#     # Retrieve the input names
#     in_names <- names(x) # All names in the input
#     # Check if there are not more than one req with NULL names, and if there is one, update
#     # its names to include all names that are not included in any other req, as well as any
#     # required names
#     if (length(rridx)) {
#       if (length(rridx) > 1) {
#         rlang::abort(
#           class = "pviem_internal_error",
#           message = c(
#             "Internal error:",
#             "x" = "Some reqs have NULL names, but is_df is FALSE.",
#             "i" = "Please report this to the package developers."
#           )
#         )
#       }
#       rridx_names <- union(reqs[[rridx]]$names, setdiff(in_names, names_))
#       if (length(rridx_names)) {
#         reqs[[rridx]]$names <- rridx_names
#         # print(names(reqs[[rridx]]))
#         # stop()
#         names_ <- union(names_, rridx_names)
#       } else {
#         reqs[[rridx]] <- NULL
#       }
#     }
#     req_names <- unlist(lapply(
#       reqs,
#       \(req) {
#         if (!isFALSE(req$required)) {
#           if (is.character(req$required)) req$required else req$names
#         }
#       }
#     )) # All required names

#     #-- CHECK FOR UNRECOGNIZED NAMES IN THE INPUT --#

#     missing_names <- setdiff(req_names, in_names)
#     if (length(missing_names)) {
#       checks <- c(
#         checks,
#         list(missing = sprintf("Missing required %s: %s.", tag, paste(missing_names, collapse = ", ")))
#       )
#     }
#     if (!partial) {
#       unknown_names <- setdiff(in_names, names_)
#       if (length(unknown_names)) {
#         checks <- c(
#           checks,
#           list(unknown = sprintf("Unrecognized %s: %s.", tag, paste(unknown_names, collapse = ", ")))
#         )
#       }
#     }
#     # Update names_ to only include names that are present in the input
#     names_ <- intersect(names_, in_names)

#     #-- CHECK FOR PROBLEMS IN THE INPUT --#

#     checks_ <- lapply(reqs, \(req) {
#       check <- NULL
#       x_names <- intersect(req$names, in_names)
#       if (length(x_names)) {
#         name_type <- req$name_type
#         value_type <- req$value_type

#         if (!is.null(name_type)) {
#           name_type$x_name <- sprintf(
#             "%same(s) [%s]",
#             if (is_df) "Column n" else "N",
#             .truncate(x_names, n = 10, enclose = TRUE)
#           )

#           name_check <- do.call(checker, c(list(x = x_names), name_type))
#           if (!isTRUE(name_check)) {
#             check <- c(check, name = name_check)
#           }
#         }
#         if (!is.null(value_type)) {
#           value_type$x_name <- ""
#           value_check <- sapply(
#             x[x_names],
#             \(value) do.call(checker, c(list(x = value), value_type)),
#             simplify = FALSE
#           )
#           invalid_idx <- vapply(value_check, is.character, logical(1)) |> which()
#           if (length(invalid_idx)) {
#             vx_name <- sprintf(
#               "Values of the %s(s) [%s]",
#               if (!is_df) "name" else "column",
#               .truncate(x_names[invalid_idx], n = 10, enclose = TRUE)
#             )
#             check <- c(check, value = sprintf("%s%s", vx_name, value_check[[invalid_idx[1]]]))
#           }
#         }
#       }
#       check
#     }) |>
#       Filter(Negate(is.null), x = _)
#     # If there are any checks, add them to the main checks list
#     checks <- c(checks, checks_)
#   }

#   #-- FINAL VERDICT --#
#   if (rlang::is_empty(checks) || isTRUE(checks)) {
#     return(invisible(TRUE))
#   }
#   # if (is.list(checks)) {
#   #   checks <- c(
#   #     list(
#   #       sprintf("Problem with the %s '%s':", if (is_df) "data frame" else "list", x_name %||% "input")
#   #     ),
#   #     checks
#   #   )
#   # }
#   checks
# }

# # data.frame checker
# #' @rdname checker
# #' @method checker df
# #'
# #' @export
# #'
# checker.df <- function(type, x, ..., reqs = NULL, .args = NULL, x_name = NULL) {
#   if (!is.null(.args)) {
#     type$args[names(.args)] <- .args
#   }
#   if (do.call(checkmate::test_data_frame, c(list(x), type$args))) {
#     check <- NextMethod(is_df = TRUE)
#     if (isTRUE(check)) {
#       return(invisible(TRUE))
#     }
#     check
#   } else {
#     sprintf("%s must be %s.", x_name %||% "Argument", type$description)
#   }
# }

# # # Make reqs
# # make_reqs <- function(type, ...) {
# #   reqs <- list(...)
# #   if (!is.null(type$args)) {
# #     reqs[names(type$args)] <- type$args
# #   }
# #   reqs
# # }
