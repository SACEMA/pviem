# Constants and environments that other files need

## Create package environment at load time
pviem_env <- new.env(parent = emptyenv())

## Column mappings (to be set by users through setup_pviem() on package load)
pviem_env$col_map <- list()

pviem_env$ADMIN_SEP <- "__"
pviem_env$JOIN_SEP <- "__"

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
pviem_env$DATA_SPECS <- list() # To be generated based on column mappings through get_data_specs() in setup_pviem()

# Data type checks specifications
pviem_env$EFFICACY_TYPE_PATT <- list(per_dose = "per[\\s\\W_]*dose", n_doses = "n[\\s\\W_]*doses")
# split_patt <- "[^a-zA-Z0-9.]+"
#----------
pviem_env$PATTERNS <- list(
  numeric = list(
    base = c("numeric", "integer"),
    description = "be numeric"
  ),
  integer = list(
    base = c("integer", "numeric"),
    # regex = "\\d+\\.?0*",
    check_fn = \(x) is.integer(x) || all(floor(x) == x),
    description = "be integer"
  ),
  unit_interval = list(
    base = c("numeric", "integer"),
    # regex = "0*(0(\\.\\d+)?|1(\\.0+)?)",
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
#' Configure column mappings for the data. This allows users to specify which
#' columns in their data correspond to the expected roles (e.g., year, month, live births).
#'
#' @param admin `[character]` Column(s) identifying administrative units (default "dist_code").
#' If multiple columns are provided, they  should be provided in order from the highest to the
#' lowest administrative level (e.g., c("admin0", "admin1", "admin2")). The combination of these
#' columns will be used to identify unique administrative units.
#' @param year `[character(1)]` Name of the year column (default "year")
#' @param month `[character(1)]` Name of the month column (default "month").
#' @param birth `[character(1)]` Name of live births column (default "live_births")
#' @param monthly `[logical(1)]` Whether the data is monthly (TRUE) or yearly (FALSE) (default FALSE).
#'
#' @return A named list of the column mappings that were set (invisible) keeping the unspecified
#' mappings as their default values. When no arguments are provided, all mappings are set to their
#' default values.
#'
#' @note
#' All the column mappings provided through this function are stored in the package environment
#' and used by other functions to retrieve the relevant columns from the data. This allows for
#' flexibility in the structure of the input data (`ri_data`, `live_births` and `birth_seasonality`),
#' as users can specify which columns correspond  to the expected roles. Therefore, it is important
#' to ensure that the column names provided in the mappings match those in the input data.
#'
#' Note that when `monthly` is set to TRUE:
#' - The `month` column will be required in `ri_data` and `live_births` data.
#' - `birth_seasonality` data will not be used, so no need to provide it.
#'
#' IMPORTANT: This function should be called at the beginning of the analysis to ensure that all
#' other functions work correctly with the provided data. The setup will persist for the duration
#' of the R session, so it only needs to be called once unless you want to change it during the session.
#'
#' @export
setup_pviem <- function(
  admin = "dist_code",
  year = "year",
  month = 'month',
  birth = "live_births",
  monthly = FALSE
) {
  lifecycle::signal_stage("experimental", "setup_pviem()")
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

  invisible(pviem_env$col_map)
}

#' @title Validation column mapping
#' @description Validate the column mapping provided to `setup_pviem()`.
#' @param map `[list]` A list of column mappings to validate.
#' @return TRUE if the mapping is valid, an error message otherwise.
#'
#' @keywords internal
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
#' @param col_map `[list]` Column mappings, typically from `pviem_env$col_map`.
#' @return A list of data specifications for different data types, including variable types, required columns,
#' and raw columns.
#'
#' @keywords internal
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
          req_cols = c('vaccine', 'vaccine_type', 'serotype', 'dose', 'efficacy', 'from', 'to'),
          raw_cols = c('vaccine_type', 'serotype', 'type', 'dose_num', 'efficacy', 'from', 'to')
        ),
        ri_data = list(
          type = cm_types[non_dose_cols],
          type_fn = \(dose_cols) dose_cols |> sapply(\(col) list(class = 'numeric', allow.na = TRUE), simplify = FALSE),
          req_cols = id_cols #,
          # opt_cols = birth
        ),
        live_births = list(
          type = cm_types[non_dose_cols],
          req_cols = non_dose_cols
        ),
        birth_seasonality = list(
          # TODO Need to normalize month and birth columns to match the other data specs
          # type = cm_types[c(admin, month, birth)],
          # req_cols = c(admin, month, birth)
          type = c(cm_types[c(admin, month)], list(births = list(class = 'numeric'))),
          req_cols = c(admin, month, 'births')
        )
      )
    })
}
