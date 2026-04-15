# Type <- S7::new_class(
#   "Type",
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

# VecType <- S7::new_class(
#   "VecType",
#   parent = Type,
#   properties = list(
#     len = NULL | S7::class_integer,
#     min_len = NULL | S7::class_integer,
#     max_len = NULL | S7::class_integer,
#     na.ok = S7::new_property(S7::class_logical, default = TRUE),
#     all_na.ok = S7::new_property(S7::class_logical, default = TRUE),
#     unique = S7::new_property(S7::class_logical, default = FALSE),
#     label = S7::new_property(S7::class_character, default = "an atomic"),
#     description = S7::new_property(
#       S7::class_character,
#       default = quote({
#         size_type <- if (!is.null(len)) {
#           if (len == 1) {
#             "scalar"
#           } else {
#             sprintf("vector of length %d", len)
#           }
#         } else if (!is.null(min_len) && !is.null(max_len)) {
#           sprintf("vector with length between %d and %d", min_len, max_len)
#         } else if (!is.null(min_len)) {
#           sprintf("vector with length at least %d", min_len)
#         } else if (!is.null(max_len)) {
#           sprintf("vector with length at most %d", max_len)
#         } else {
#           "vector"
#         }
#         sprintf("%s %s", label, size_type)
#       })
#     )
#   )
# )
# # NumType <- S7::new_class(
# #   "NumType",
# #   parent = VecType,
# #   properties = list(
# #     lower = S7::new_property(S7::class_numeric, default = -Inf),
# #     upper = S7::new_property(S7::class_numeric, default = Inf),
# #     finite = S7::new_property(S7::class_logical, default = FALSE),
# #     label = S7::new_property(S7::class_character, getter = function(self) "a numeric")
# #   )
# # )
# # IntType <- S7::new_class(
# #   "IntType",
# #   parent = NumType,
# #   properties = list(
# #     label = S7::new_property(S7::class_character, getter = function(self) "an integerish numeric")
# #   )
# # )
# # StrType <- S7::new_class(
# #   "StrType",
# #   parent = VecType,
# #   properties = list(
# #     ignore.case = S7::new_property(S7::class_logical, default = FALSE),
# #     label = S7::new_property(S7::class_character, getter = function(self) "a character")
# #   )
# # )

# # PatternType <- S7::new_class(
# #   "PatternType",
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
# # SubsetType <- S7::new_class(
# #   "SubsetType",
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

# ListType <- S7::new_class(
#   "ListType",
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

# KeyValType <- S7::new_class(
#   "KeyValType",
#   properties = list(
#     names = NULL | S7::class_character,
#     keys_type = NULL | VecType,
#     values_type = NULL | Type,
#     required = S7::new_property(S7::class_logical | S7::class_character, default = FALSE)
#   )
# )

# DictType <- S7::new_class(
#   "DictType",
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

# DfType <- S7::new_class(
#   "DfType",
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
