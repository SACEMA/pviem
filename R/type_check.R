Type <- S7::new_class(
  "Type",
  properties = list(
    base = S7::new_property(S7::class_character, default = quote(rlang::abort("@base is required"))),
    checker = S7::class_function,
    regex = S7::new_property(S7::class_character, default = NA_character_),
    alias = S7::new_property(S7::class_character, default = NA_character_),
    description = S7::new_property(S7::class_character, default = NA_character_),
    nullable = S7::new_property(S7::class_logical, default = FALSE),
    can_be_empty = S7::new_property(S7::class_logical, default = FALSE),
    allow.na = S7::new_property(S7::class_logical, default = FALSE),
    ignore.case = S7::new_property(S7::class_logical, default = FALSE),
    named = S7::new_property(S7::class_logical, default = FALSE)
  ),
  validator = function(self) {
    if (!is.na(self@regex) && (is.na(self@description) || !nzchar(self@description))) {
      "@description is required for regex checks."
    }
  }
)
error_handler <- S7::new_generic("error_handler", "type", function(type, x, ...) {
  S7::S7_dispatch()
})

S7::method(error_handler, Type) <- function(type, x, ...) {
  # NULL check
  if (is.null(x) && !isTRUE(type@nullable)) {
    return("must not be NULL.")
  }

  # Type inheritance check
  if (!is.null(x)) {
    base_ok <- any(sapply(type@base, function(t) {
      check_func <- get0(paste0("is.", t), mode = "function")
      is.function(check_func) && check_func(x)
    }))
    if (!base_ok) {
      must <- paste(type@base, collapse = " or ")
      not <- class(x) |> data.table::last()
      return(sprintf("must be of type '%s'; not '%s'.", must, not))
    }

    # Empty check
    is_empty <- if (is.data.frame(x)) nrow(x) == 0 else length(x) == 0
    if (is_empty && !isTRUE(type@can_be_empty)) {
      return("must not be empty.")
    }

    # Vector validation
    if (!is.data.frame(x) && rlang::is_vector(x) && !is_empty) {
      if (isTRUE(type@named) && !rlang::is_named(x)) {
        return("must be a named list/vector.")
      }
      if (!isTRUE(type@allow.na) && anyNA(x)) {
        return("must not contain NA values.")
      }

      # Clean data and validate
      x_clean <- x[!is.na(x)]
      if (length(x_clean) > 0) {
        if (!is.null(body(type@checker))) {
          check_ok <- type@checker(x_clean, ...)
          if (is.character(check_ok)) {
            return(paste("must", check_ok))
          }
        } else if (
          !is.na(type@regex) &&
            !check_pattern(x_clean, type@regex, exact = TRUE, ignore.case = type@ignore.case)
        ) {
          return(paste("must", type@description))
        }
      }
    }
  }
  TRUE
}
