# Constants and environments that other files need

## Create package environment at load time
pviem_env <- new.env(parent = emptyenv())

## Column mappings (to be set by users through config_pviem() on package load)
pviem_env$col_map <- list()

pviem_env$ADMIN_SEP <- ":::"
pviem_env$JOIN_SEP <- "->"

## Missing doses imputation
pviem_env$IMPUTATION_MODES <- c("stochastic", "deterministic", "custom")
pviem_env$SAMPLE_MODES <- list(
  "stochastic" = c("uniform", "position", "gaussian"),
  "deterministic" = c("mean", "min", "max"),
  "custom" = NULL
)

## Dose shifting
pviem_env$SHIFT_MODES <- c("full", "partial")

## Extra-doses handling
pviem_env$HED_ASSUMPTIONS <- c("redistribute", "discard", "scale")

## Doses distribution
pviem_env$DD_ASSUMPTIONS <- c("organised", "random")

# Data specifications
pviem_env$DATA_SPECS <- list() # To be generated based on column mappings through get_data_specs() in config_pviem()

# Data type checks specifications
pviem_env$EFFICACY_TYPE_PATT <- list(per_dose = "per[\\s\\W_]*dose", n_doses = "n[\\s\\W_]*doses")
# split_patt <- "[^a-zA-Z0-9.]+"

#---------- TYPES
pviem_env$BASE_TYPES <- list(
  # Base types
  # vec = list(
  #   description = quote(sprintf("a %s", size_type))
  # ),
  num = list(parent = 'vec', description = quote(sprintf("be a numeric %s", size_type))),
  int = list(parent = 'vec', description = quote(sprintf("be an integer %s", size_type))),
  chr = list(parent = 'vec', description = quote(sprintf("be a character %s", size_type))),
  list_ = list(description = "be a list"),
  df = list(parent = 'dict', description = "be a data.frame"),
  # )
  # COMP_TYPES <- list(
  # Composite types
  dict = list(parent = 'list_', description = "be a dictionary-like list"),
  subset = list(
    parent = 'vec',
    base = c("chr", "int"),
    description = quote(sprintf("be a subset of {%s}", paste(unique(set), collapse = ", ")))
  ),
  pattern = list(
    parent = 'vec',
    base = 'chr',
    description = quote(sprintf(
      "match the %s '%s'",
      if (!is.null(pattern)) "regex pattern" else "fixed string",
      pattern %||% fixed
    ))
  )
)

pviem_env$BASE_TYPES <- sapply(
  names(pviem_env$BASE_TYPES),
  \(type) {
    type_info <- pviem_env$BASE_TYPES[[type]]
    .class <- type
    if (!is.null(type_info$parent)) {
      .class <- c(.class, type_info$parent)
      type_info$parent <- NULL
    }
    class(type_info) <- .class
    type_info
  },
  USE.NAMES = TRUE,
  simplify = FALSE
)
pviem_env$BASE_TYPES <- lapply(pviem_env$BASE_TYPES, \(type) {
  if (!is.null(type$base)) {
    type$base <- pviem_env$BASE_TYPES[type$base]
  }
  type
})

set_type <- function(type, ..., .base = NULL, description = NULL) {
  type <- pviem_env$BASE_TYPES[[type]]
  if (!is.null(description)) {
    type$description <- description
  }
  if (!is.null(.base)) {
    .base <- list(base = pviem_env$BASE_TYPES[[.base]])
    class(type) <- c('custom', class(type))
  }
  return(
    c(list(type = type), .base, list(...))
  )
}
get_type <- function(type) {
  return(pviem_env$BASE_TYPES[[type]])
}

pviem_env$TYPES2 <- list(
  numeric = set_type("num"),
  integer = set_type("int"),
  character = set_type("chr"),
  # list = set_type("list_"),
  # data.frame = set_type("df"),
  # subset = set_type("subset", base = c("chr", "int")),
  # pattern = set_type("pattern", base = 'chr')
  proba = set_type(
    type = "num",
    .base = "num",
    .args = list(lower = 0, upper = 1),
    description = "be between 0 and 1"
  ),
  dose_num = list(
    type = "num",
    .base = "num",
    .args = list(lower = 1, upper = 9),
    description = "be between 1 and 9"
    # TODO: Change stringi::stri_extract_last_charclass to stringi::stri_extract_last_regex in the code
    # in case the dose number can be more than one digit in the future, and update the regex accordingly
  ),
  dose = list(
    base = c("character", "factor"),
    regex = \(vaccine) sprintf("(%s)\\d", paste(unique(vaccine), collapse = "|")),
    description = \(vaccine) {
      sprintf(
        paste(
          "match <vaccine><dose_num> pattern with <vaccine>, one of [%s].",
          "<dose_num> is a positive one digit integer indicating the dose number"
        ),
        paste(unique(vaccine), collapse = ", ")
      )
    }
  )
)

pviem_env$TYPES <- list(
  numeric = list(
    base = c("numeric", "integer"),
    description = "be numeric"
  ),
  integer = list(
    base = c("integer", "numeric"),
    check_fn = \(x, ...) rlang::is_integerish(x, ...),
    description = "be integer"
  ),
  unit_interval = list(
    base = c("numeric", "integer"),
    check_fn = \(x) all(data.table::between(x, 0, 1)),
    description = "be numeric value between 0 and 1"
  ),
  character = list(
    base = c("character", "factor"),
    description = "be character"
  ),
  serotype = list(
    base = c("character", "factor"),
    regex = "^\\S+$",
    description = "be character with no whitespace"
  ),
  vaccine = list(
    base = c("character", "factor"),
    regex = "^\\S+$",
    description = "be character with no whitespace",
    alias = \(vaccine) sprintf("%s", paste(unique(vaccine), collapse = "|"))
  ),
  vaccine_type = list(
    base = c("character", "factor"),
    regex = \(vaccine) sprintf("^\\S*(?:%s)\\S*$", paste(unique(vaccine), collapse = "|")),
    description = \(vaccine) {
      sprintf(
        paste(
          "match <prefix><vaccine><suffix> pattern with <vaccine>, one of [%s].",
          "<prefix> and <suffix> can be empty or any valid string without whitespace.",
          "i.e. tOPV and mOPV1 are valid OPV vaccine types while IPV is a valid IPV vaccine type"
        ),
        paste(unique(vaccine), collapse = ", ")
      )
    }
  ),
  dose_num = list(
    base = c("integer", "numeric"),
    # TODO: Change stringi::stri_extract_last_charclass to stringi::stri_extract_last_regex in the code
    # in case the dose number can be more than one digit in the future, and update the regex accordingly
    regex = "\\p{N}", # equivalent to "\\d" but also matches other unicode digits, in case dose number
    # includes non-ASCII digits in the future
    description = "be integer" #,
    # alias = "\\d$"
    # alias = "\\p{N}"
  ),
  dose = list(
    base = c("character", "factor"),
    regex = \(vaccine) sprintf("(%s)\\d", paste(unique(vaccine), collapse = "|")),
    description = \(vaccine) {
      sprintf(
        paste(
          "match <vaccine><dose_num> pattern with <vaccine>, one of [%s].",
          "<dose_num> is a positive one digit integer indicating the dose number"
        ),
        paste(unique(vaccine), collapse = ", ")
      )
    }
  ),
  age_unit = list(
    base = c("character", "factor"),
    regex = "week|month|year",
    description = "be either week, month, or year. It's case insensitive",
    ignore.case = TRUE
  ),
  efficacy_type = list(
    base = c("character", "factor"),
    regex = paste(pviem_env$EFFICACY_TYPE_PATT, collapse = "|"),
    description = paste(
      "be either n-doses or per-dose; the dash (-) may be any non-word character",
      "(e.g., space, _, ~). It's case insensitive"
    ),
    ignore.case = TRUE
  )
)

# Lock the environment and its bindings to prevent accidental modifications to configuration variables
lockEnvironment(pviem_env, bindings = FALSE)

# Setup functions for column mappings and data specifications

#' @title Configure column mappings
#' @description `r lifecycle::badge("experimental")`
#'
#' Sets up column name mappings between user data and package expectations.
#' This function defines which columns in your datasets correspond to required
#' roles (e.g., administrative units, year, month, live births) for all subsequent
#' PVIEM operations.
#'
#' @inheritParams commonParams
#' @param admin `[character]` Column(s) identifying administrative units. Default `"dist_code"`.
#'   For multiple levels, provide from highest to lowest (i.e., `c("admin1", "admin2")`).
#' @param year `[character(1)]` Name of the year column (default `"year"`)
#' @param month `[character(1)]` Name of the month column (default `"month"`)
#' @param birth `[character(1)]` Name of live births column (default `"live_births"`)
#' @param monthly `[logical(1)]` Is RI data monthly? Default `FALSE` (yearly).
#'
#' @return `[list]` Invisibly returns the complete column mapping configuration.
#'
#' @details
#' ## Purpose
#' This function creates a flexible interface between your data and PVIEM's internal
#' functions. Instead of forcing specific column names, you can map your existing
#' column names to the roles PVIEM expects.
#'
#' ## How it works
#' The configuration is stored in the package's internal environment (`pviem_env`)
#' and persists for the entire R session. All subsequent functions (e.g.,
#' [validate_all_data()], [compute_immunity_samples()]) will use these mappings.
#'
#' ## Data resolution modes
#'
#' ### Monthly data (`monthly = TRUE`)
#' - **Requires**: `month` column in `ri_data`
#' - **Birth seasonality**: Not used (seasonality derived directly from monthly births)
#' - **Time identifier**: Combination of `year` + `month`
#' - **Uniqueness**: Each row must be unique by `admin` + `year` + `month` columns in the
#'   related datasets (e.g., RI data, birth seasonality data)
#'
#' ### Yearly data (`monthly = FALSE`)
#' - **Requires**: No `month` column in `ri_data`
#' - **Birth seasonality** (optional): Used for monthly distribution of yearly births.
#'   Should contain `month` and `birth` columns with monthly birth distribution (see
#'   [dummy_birth_seasonality]).
#' - **Time identifier**: `year` only
#' - **Uniqueness**: Each row must be unique by `admin` + `year` columns in the related
#'   datasets (e.g., RI data, birth seasonality data)
#'
#' @section Important notes:
#' 1. **Call this first**: Always run `config_pviem()` before any analysis functions
#' 2. **Match column names**: Ensure mapped column names exist in your data
#' 3. **Consistency**: Same mappings apply to all datasets (RI, seasonality, etc.)
#' 4. **Defaults**: The default mappings are set to match the data structures used
#'    in the package's version <= 0.1.2.
#'
#' @seealso [validate_all_data()], [compute_immunity_samples()], [dummy_yearly_ri_data],
#' [dummy_monthly_ri_data], [dummy_birth_seasonality]
#'
#' @examples
#' \donttest{
#' # Validate the package internal yearly RI data fails without setup because the default
#' # `admin` columns mapping do not match the internal data structure
#' try(validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info))
#'
#' # Validate the package internal yearly RI data works with setup but monthly RI data
#' # fails when `monthly` is not set to TRUE as the month column is missing
#' with_config(list(admin = c("prov_code", "dist_code")), {
#'   validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info)
#'   try(validate_ri_data(dummy_monthly_ri_data, prep_dummy_vs_info))
#' }) # with_config automatically resets the setup after the block
#'
#' # Validate the package internal monthly RI data works with setup when `monthly` is
#' # set to TRUE, but yearly RI data fails as the month column is not expected
#' with_config(list(admin = c("prov_code", "dist_code"), monthly = TRUE), {
#'   validate_ri_data(dummy_monthly_ri_data, prep_dummy_vs_info)
#'   try(validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info))
#' })
#' }
#'
#' @export
#'
config_pviem <- function(
  ...,
  admin = "dist_code",
  year = "year",
  month = 'month',
  birth = "live_births",
  monthly = FALSE
) {
  abort_unused_args()
  lifecycle::signal_stage("experimental", "config_pviem()")

  col_map <- list(
    admin = admin,
    year = year,
    month = month,
    birth = birth,
    monthly = monthly
  )
  # Validate
  validate_column_map(col_map)
  # Update the environment with the new mappings
  time_ <- unlist(col_map[c("year", if (monthly) "month" else NULL)]) |> unname()
  id_cols <- c(col_map$admin, time_)
  ndc <- c(id_cols, col_map$birth)
  pviem_env$col_map <- c(
    col_map,
    list(
      time = time_,
      id_cols = id_cols,
      non_dose_cols = ndc,
      time_step = if (monthly) 12 else 1
    )
  )
  pviem_env$DATA_SPECS <- get_data_specs()

  invisible(col_map)
}

#' @title Get current column mappings
#' @description
#' Retrieves the current column mapping configuration set by [config_pviem()].
#'
#' @return `[list]` Current column mappings, or `NULL` if [config_pviem()] hasn't been called.
#'
#' @examples
#' \donttest{
#' # Get default column mappings before setup
#' get_pviem_config()
#' with_config(list(admin = c("province", "district"), birth = "monthly_births"), {
#'   get_pviem_config()
#' })
#' # After with_config, mappings revert to default
#' get_pviem_config()
#' }
#'
#' @seealso [config_pviem()], [with_config()], [local_config()]
#' @export
get_pviem_config <- function() {
  if (is.null(pviem_env$col_map)) {
    warning("config_pviem() hasn't been called yet. Using defaults.", call. = FALSE)
    return(NULL)
  }
  pviem_env$col_map[.formal_args(config_pviem)]
}


#' @title Internal package setup setter and resetter functions for withr
#' @description These functions are used internally by [with_config()] and [local_config()] to temporarily
#' modify the package's setup state.
#'
#' @param .setup `[list]` A named list of new setup values to apply temporarily. The names should correspond
#' to the arguments of `config_pviem()`.
#'
#' @return `[list]` Same as `.setup` with the old setup values.
#'
#' @keywords internal
#'
setup_setter <- function(.setup) {
  args <- .formal_args(config_pviem)
  old_setup <- pviem_env$col_map[args]
  .setup <- utils::modifyList(old_setup, .setup)
  do.call(config_pviem, .setup)
  old_setup
}

#' @title Temporarily modify package setup
#' @description
#' `with_config()` runs code with a temporary modification to the package's
#' setup state. `local_config()` modifies the state for the duration of the
#' current scope (e.g., within a function).
#'
#' These functions are useful for testing or temporarily changing how your
#' package's `config_pviem()` function configures the environment.
#'
#' @param new `[list]` A named list of new setup values to apply temporarily. The names should correspond
#' to the arguments of `config_pviem()`.
#' @param code `[any]` Code to execute in the temporary environment (for `with_config()`).
#' @param .local_envir `[environment]⁠` Environment used for scoping the change in `local_config()`.
#'
#' @return `[any]` The results of the evaluation of the code argument.
#'
#' @examples
#' \donttest{
#' # Temporarily change setup for a block of code
#' get_pviem_config()$admin # Default mappings
#' with_config(list(admin = c("province", "state")), {
#'   get_pviem_config()$admin # Temporary mappings within this block
#' })
#' get_pviem_config()$admin # Back to default mappings
#'
#' # Change setup for the duration of a function
#' my_function <- function() {
#'   local_config(list(monthly = TRUE))
#'   get_pviem_config()$monthly # Monthly mapping within this function
#' }
#' my_function()
#' get_pviem_config()$monthly # Back to default mapping
#' }
#'
#' @seealso
#' [config_pviem()] for the underlying setup function,
#' [get_pviem_config()] to retrieve current mappings
#'
#' @export
#'
with_config <- withr::with_(set = setup_setter)

#' @rdname with_config
#' @export
#'
local_config <- withr::local_(set = setup_setter)


#' @title Validation column mapping
#' @description Validate the column mapping provided to `config_pviem()`.
#'
#' @param map `[list]` A list of column mappings to validate.
#'
#' @return TRUE if the mapping is valid, an error message otherwise.
#'
#' @keywords internal
#'
validate_column_map <- function(map) {
  if (!rlang::is_empty(map)) {
    if (any(map |> sapply(rlang::is_empty))) {
      rlang::abort(
        "None of the column mappings can be empty or NULL.",
        class = 'pviem_bad_arg_error'
      )
    }
    if (length(map$admin) < 1) {
      rlang::abort("'admin' must be at least one column name", class = 'pviem_bad_arg_error')
    }
    map_len <- sapply(map[setdiff(names(map), "admin")], length)
    if ((any(map_len != 1))) {
      rlang::abort(
        "All column names except 'admin' must be a single character string",
        class = 'pviem_bad_arg_error'
      )
    }
  }
  invisible(TRUE)
}


#' @title Get data specifications based on column mappings
#' @description Generate data specifications for different data types based on the current column mappings.
#' This function uses the column mappings to create a list of data specifications for various data types.
#'
#' @param col_map `[list]` Column mappings, typically from `pviem_env$col_map`.
#' @return A list of data specifications for different data types, including variable types, required columns,
#' and raw columns.
#'
#' @keywords internal
#'
get_data_specs <- function(col_map = pviem_env$col_map) {
  col_map |>
    with({
      cm_types <- c(
        sapply(admin, \(col) list(class = 'character'), simplify = FALSE),
        sapply(c(time, month) |> unique(), \(col) list(class = 'integer'), simplify = FALSE),
        sapply(birth, \(col) list(class = 'numeric'), simplify = FALSE)
      )
      list(
        vs_info = list(
          type = list(
            vaccine = list(class = 'vaccine'),
            dose = list(class = 'dose', args = 'vaccine'),
            dose_num = list(class = 'dose_num'),
            age = list(class = 'numeric'),
            age_unit = list(class = 'age_unit')
          ),
          id_cols = c('dose'),
          id_cols_raw = c('vaccine', 'dose_num'),
          req_cols = c('vaccine', 'dose', 'age'),
          raw_cols = c('vaccine', 'dose_num', 'age', 'age_unit')
        ),
        efficacy = list(
          type = list(
            vaccine = list(class = 'vaccine'),
            vaccine_type = list(class = 'vaccine_type', args = TRUE), # Means would be provided through the function
            serotype = list(class = 'serotype'),
            type = list(class = 'efficacy_type'),
            dose = list(class = 'dose', args = TRUE),
            dose_num = list(class = 'dose_num'),
            efficacy = list(class = 'unit_interval'),
            from = list(class = 'integer', allow.na = TRUE),
            to = list(class = 'integer', allow.na = TRUE)
          ),
          id_cols = c('serotype', 'vaccine_type', 'dose'),
          id_cols_raw = c('serotype', 'vaccine_type', 'dose_num'),
          req_cols = c('serotype', 'vaccine', 'vaccine_type', 'dose', 'efficacy', 'from', 'to'),
          raw_cols = c('serotype', 'vaccine_type', 'type', 'dose_num', 'efficacy', 'from', 'to')
        ),
        ri_data = list(
          type = cm_types[non_dose_cols],
          type_fn = \(dose_cols) dose_cols |> sapply(\(col) list(class = 'numeric', allow.na = TRUE), simplify = FALSE),
          id_cols = id_cols,
          req_cols = id_cols #, # TODO: Should be non_dose_cols when birth column is required in ri_data.
          # opt_cols = birth
        ),
        live_births = list(
          type = cm_types[non_dose_cols],
          id_cols = id_cols,
          req_cols = non_dose_cols
        ),
        birth_seasonality = list(
          type = cm_types[c(admin, month, birth)],
          id_cols = c(admin, month),
          req_cols = c(admin, month, birth)
        )
      )
    })
}
