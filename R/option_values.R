# Mostly used values and options
## Missing doses imputation
.imputation_mode_options <- c("stochastic", "deterministic", "custom")
.sample_mode_options <- list(
  "stochastic" = c("uniform", "position", "gaussian"),
  "deterministic" = c("mean", "min", "max"),
  "custom" = NULL
)

## Dose shifting
.shift_mode_options = c("full", "partial")

## Extra-doses handling
.hed_assumption_options = c("redistribute", "discard", "scale")

## Doses distribution
.dd_assumption_options = c("organised", "random")

.non_dose_cols <- c('dist_code', 'year', 'live_births')

# Data specifications
.data_specs = list(
  vs_info = list(
    type = list(
      vaccine = c('character', 'factor'),
      dose = c('character', 'factor'),
      dose_num = c('numeric', 'integer'),
      age = c('numeric', 'integer'),
      age_unit = c('character', 'factor')
    ),
    req_cols = c('vaccine', 'dose', 'age'),
    raw_cols = c('vaccine', 'dose_num', 'age', 'age_unit')
  ),
  efficacy = list(
    type = list(
      vaccine = c('character', 'factor'),
      vaccine_type = c('character', 'factor'),
      serotype = c('character', 'factor'),
      type = c('character', 'factor'),
      dose = c('character', 'factor'),
      dose_num = c('numeric', 'integer'),
      efficacy = c('numeric', 'integer'),
      from = c('numeric', 'integer'),
      to = c('numeric', 'integer')
    ),
    req_cols = c('vaccine', 'vaccine_type', 'serotype', 'dose', 'efficacy', 'from', 'to'),
    raw_cols = c('vaccine_type', 'serotype', 'type', 'dose_num', 'efficacy', 'from', 'to')
  ),
  ri_data = list(
    type = list(
      dist_code = c('character', 'factor'),
      year = c('numeric', 'integer')
    ),
    type_fn = \(dose_cols) dose_cols |> sapply(\(col) c('numeric', 'integer'), simplify = FALSE),
    req_cols = c('dist_code', 'year')
  ),
  live_births = list(
    type = list(
      dist_code = c('character', 'factor'),
      year = c('numeric', 'integer'),
      live_births = c('numeric', 'integer')
    ),
    req_cols = c('dist_code', 'year', 'live_births')
  ),
  birth_seasonality = list(
    type = list(
      dist_code = c('character', 'factor'),
      month = c('numeric', 'integer'),
      births = c('numeric', 'integer')
    ),
    req_cols = c('dist_code', 'month', 'births')
  )
)
