# #' @title Variable type classes
# #' @description Contains the properties for a type to be given to a variable
# #'
# #' @param name `[character(1)]` An optional name for the object being checked, used in error
# #' messages for clarity.
# #' @param check_fn A function to evaluate the check; typically a function from the checkmate
# #' package like `checkmate::test_numeric` or `checkmate::test_character`, etc. The function
# #' must return a boolean.
# #' @param args `[list]` Additional arguments to be passed to the check function, which can
# #' override the default arguments defined in the type's args. This allows for dynamic checks
# #' based on the specific context in which the checker is called.
# #' @param null.ok,empty.ok `[logical(1)]` Whether NULL/empty values are acceptable. If TRUE,
# #' NULL/empty values will pass the check.
# #' @param description `[character(1) | call]` A description of the check to be used in error
# #' messages. This can be a character string or a call that will be evaluated to generate the
# #' description dynamically based on the context of the check.
# Type := S7::new_class(
#   properties = list(
#     name = S7::new_property(S7::class_character, default = 'argument'),
#     check_fn = S7::class_function,
#     args = S7::class_list,
#     null.ok = S7::new_property(S7::class_logical, default = FALSE),
#     empty.ok = S7::new_property(S7::class_logical, default = FALSE),
#     description = S7::new_property(
#       S7::class_character,
#       default = quote(rlang::abort("@base is required"))
#     )
#   ),
#   abstract = TRUE
# )

# #' @rdname Type
# #' @param len `[integer(1) | integer(2)]` The expected/(min,max) length of the vector. When
# #' `len` is a scalar, it refers to the expected length, however, when it is an interval, it
# #' is the of the expected length of the vector.
# #'   * If `len=NULL` or `NA`, any length is accepted.
# #'   * If `len` is an interval, `NA` is accepted as an infinite bound for any of the
# #'   lower/upper bound.
# #' @param na.ok,all_na.ok `[logical(1)]` Whether `NA` values are acceptable. If `TRUE`, `NA`
# #' values will be ignored in the check; if `FALSE`, `NA` values will cause the check to fail.
# #' `all_na.ok` allows for all values to be `NA` when it is `TRUE` and `na.ok` is `TRUE.`
# #' @param unique Weither the values should be unique or not.
# #' @param label An very short indication of the variable used in the description for a more
# #' informative error message.
# VecType := S7::new_class(
#   parent = Type,
#   properties = list(
#     len = NULL | S7::class_integer,
#     na.ok = S7::new_property(S7::class_logical, default = TRUE),
#     all_na.ok = S7::new_property(S7::class_logical, default = TRUE),
#     unique = S7::new_property(S7::class_logical, default = FALSE),
#     label = S7::new_property(S7::class_character, default = "an atomic"),
#     description = S7::new_property(
#       S7::class_character,
#       default = quote({
#         size_type <- if (is.null(len) || all(is.na(len))) {
#           "vector"
#         } else if (length(len) == 1) {
#           if (len == 1) "scalar" else sprintf("vector of length %d", len)
#         } else if (is.na(len[2])) {
#           sprintf("vector with length at least %d", len[1])
#         } else if (is.na(len[1])) {
#           sprintf("vector with length at most %d", len[2])
#         } else {
#           sprintf("vector with length between %d and %d", len[1], len[2])
#         }
#         sprintf("%s %s", label, size_type)
#       })
#     )
#   )
# )
# # NumType := S7::new_class(
# #   parent = VecType,
# #   properties = list(
# #     lower = S7::new_property(S7::class_numeric, default = -Inf),
# #     upper = S7::new_property(S7::class_numeric, default = Inf),
# #     finite = S7::new_property(S7::class_logical, default = FALSE),
# #     label = S7::new_property(S7::class_character, getter = function(self) "a numeric")
# #   )
# # )
# # IntType := S7::new_class(
# #   parent = NumType,
# #   properties = list(
# #     label = S7::new_property(S7::class_character, getter = function(self) "an integerish numeric")
# #   )
# # )
# # StrType := S7::new_class(
# #   parent = VecType,
# #   properties = list(
# #     ignore.case = S7::new_property(S7::class_logical, default = FALSE),
# #     label = S7::new_property(S7::class_character, getter = function(self) "a character")
# #   )
# # )

# # PatternType := S7::new_class(
# #   parent = Type,
# #   properties = list(
# #     # type = StrType,
# #     pattern = S7::new_property(S7::class_character, default = quote(rlang::abort("@pattern is required"))),
# #     label = S7::new_property(S7::class_character, default = quote(sprintf("matching the pattern '%s'", pattern))),
# #     description = S7::new_property(
# #       S7::class_character,
# #       default = quote(sprintf("%s %s", label, type@description))
# #     )
# #   )
# # )
# # SubsetType := S7::new_class(
# #   parent = Type,
# #   properties = list(
# #     type = VecType,
# #     set = S7::new_property(S7::class_atomic, default = quote(rlang::abort("@set is required"))),
# #     description = S7::new_property(
# #       S7::class_character,
# #       default = quote(sprintf("%s subset of {%s}", type@description, paste(unique(set), collapse = ", ")))
# #     )
# #   )
# # )

# ListType := S7::new_class(
#   parent = Type,
#   properties = list(
#     len = NULL | S7::class_integer,
#     min_len = NULL | S7::class_integer,
#     max_len = NULL | S7::class_integer,
#     names = S7::new_property(
#       NULL | S7::class_character,
#       validator = \(value) {
#         opts <- c("unnamed", "named", "unique", "strict")
#         if (!is.null(value) && !value %in% opts) {
#           sprintf("must be one of %s.", paste(opts, collapse = ", "))
#         }
#       }
#     ),
#     unique = S7::new_property(S7::class_logical, default = FALSE),
#     description = S7::new_property(
#       S7::class_character,
#       default = quote({
#         size_type <- if (!is.null(len)) {
#           sprintf(" of length %d", len)
#         } else if (!is.null(min_len) && !is.null(max_len)) {
#           sprintf(" with length between %d and %d", min_len, max_len)
#         } else if (!is.null(min_len)) {
#           sprintf(" with length at least %d", min_len)
#         } else if (!is.null(max_len)) {
#           sprintf(" with length at most %d", max_len)
#         } else {
#           ""
#         }
#         name <- if (is.null(names)) {
#           "a"
#         } else if (names == "unnamed") {
#           "an unnamed"
#         } else if (names == "named") {
#           "a named "
#         } else if (names == "unique") {
#           "a uniquely named"
#         } else if (names == "strict") {
#           "a strictly named"
#         }
#         sprintf("%s list%s", name, size_type)
#       })
#     )
#   )
# )

# KeyValType := S7::new_class(
#   properties = list(
#     names = NULL | S7::class_character,
#     keys_type = NULL | VecType,
#     values_type = NULL | Type,
#     required = S7::new_property(S7::class_logical | S7::class_character, default = FALSE)
#   )
# )

# DictType := S7::new_class(
#   parent = ListType,
#   properties = list(
#     type = S7::new_property(
#       NULL | KeyValType | S7::class_list,
#       validator = \(value) {
#         if (is.list(value) && !all(vapply(value, \(t) S7::S7_inherits(t, KeyValType), logical(1)))) {
#           "as a list, must contain only KeyValType objects."
#         }
#       }
#     ),
#     names = S7::new_property(
#       S7::class_character,
#       validator = \(value) {
#         opts <- c("unique", "strict")
#         if (!is.null(value) && !value %in% opts) {
#           sprintf("must be one of %s.", paste(opts, collapse = ", "))
#         }
#       },
#       default = "unique"
#     )
#   )
# )

# DfType := S7::new_class(
#   parent = Type,
#   properties = list(
#     type = S7::new_property(
#       NULL | KeyValType | S7::class_list,
#       validator = \(value) {
#         if (is.list(value) && !all(vapply(value, \(t) S7::S7_inherits(t, KeyValType), logical(1)))) {
#           "as a list, must contain only KeyValType objects."
#         }
#       }
#     )
#   )
# )
