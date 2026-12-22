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

#----------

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
#' \dontshow{
#' # Save the user's configuration, then reset it to the default one. The
#' # default does not match the columns of the bundled datasets, which
#' # guarantees that the first validation below fails as shown, whatever
#' # configuration the user had set before running this example.
#' .old_config <- get_pviem_config()
#' config_pviem()
#' }
#' # The default configuration expects a single administrative column,
#' # `dist_code`, so the bundled data, which also have `prov_code`, fail
#' try(validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info))
#'
#' # Map the two administrative columns of the bundled data
#' config_pviem(admin = c("prov_code", "dist_code"))
#' validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info)
#'
#' # Monthly data also need `monthly = TRUE`. Settings not given go back to
#' # their defaults, so `admin` must be given again.
#' config_pviem(admin = c("prov_code", "dist_code"), monthly = TRUE)
#' validate_ri_data(dummy_monthly_ri_data, prep_dummy_vs_info)
#'
#' # Map your own column names, e.g. a birth column called `births`
#' ri_data <- dummy_yearly_ri_data
#' names(ri_data)[names(ri_data) == "live_births"] <- "births"
#' config_pviem(admin = c("prov_code", "dist_code"), birth = "births")
#' validate_ri_data(ri_data, prep_dummy_vs_info)
#'
#' # The active configuration
#' get_pviem_config()
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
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
#' \dontshow{
#' # Save the current configuration before this example changes it.
#' # config_pviem() changes the configuration for the whole R session, so an
#' # example must give the user back the configuration they had before it ran.
#' .old_config <- get_pviem_config()
#' }
#' # The active configuration
#' get_pviem_config()
#'
#' # After a change, it returns the new settings
#' config_pviem(admin = c("prov_code", "dist_code"), birth = "births")
#' get_pviem_config()
#'
#' # A single setting
#' get_pviem_config()$admin
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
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
#' `with_config()` runs code with a temporary change to the package
#' configuration. `local_config()` changes it for the duration of the
#' current scope (e.g., within a function).
#'
#' Both make local changes only: once the code or the scope ends, every
#' setting goes back to the value it had before the call. Only the settings
#' given in `new` change; the others keep their current values. This differs
#' from [config_pviem()], which resets every setting not given to its default
#' and keeps the new configuration for the rest of the session.
#'
#' @param new `[list]` A named list of new setup values to apply temporarily. The names should correspond
#' to the arguments of `config_pviem()`.
#' @param code `[any]` Code to execute in the temporary environment (for `with_config()`).
#' @param .local_envir `[environment]⁠` Environment used for scoping the change in `local_config()`.
#'
#' @return `[any]` The results of the evaluation of the code argument.
#'
#' @examples
#' # Temporarily change the configuration for a block of code
#' get_pviem_config()$admin # Current mapping
#' with_config(list(admin = c("province", "state")), {
#'   get_pviem_config()$admin # Temporary mapping within this block
#' })
#' get_pviem_config()$admin # Back to the mapping it had before
#'
#' # Change the configuration for the duration of a function
#' my_function <- function() {
#'   local_config(list(monthly = TRUE))
#'   get_pviem_config()$monthly # Monthly data within this function
#' }
#' my_function()
#' get_pviem_config()$monthly # Back to the value it had before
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
