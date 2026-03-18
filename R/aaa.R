# Constants and environments that other files need

## Create package environment at load time
pviem_env <- new.env(parent = emptyenv())

## Column mappings (to be set by users through setup_pviem() on package load)
pviem_env$col_map <- list()
# pviem_env$NON_DOSE_COLS <- NULL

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
pviem_env$DATA_SPECS <- list(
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
    type = list(
      dist_code = list(class = 'character'),
      year = list(class = 'integer')
    ),
    type_fn = \(dose_cols) dose_cols |> sapply(\(col) list(class = 'numeric', allow.na = TRUE), simplify = FALSE),
    req_cols = c('dist_code', 'year')
  ),
  live_births = list(
    type = list(
      dist_code = list(class = 'character'),
      year = list(class = 'integer'),
      live_births = list(class = 'numeric')
    ),
    req_cols = c('dist_code', 'year', 'live_births')
  ),
  birth_seasonality = list(
    type = list(
      dist_code = list(class = 'character'),
      month = list(class = 'integer'),
      births = list(class = 'numeric')
    ),
    req_cols = c('dist_code', 'month', 'births')
  )
)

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
    regex = "\\d",
    description = "be integer",
    alias = "\\d$"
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
lockEnvironment(pviem_env, bindings = TRUE)
