#' @title Estimate vaccine-induced immunity levels from routine immunization data
#' @description
#' * `compute_immunity_sample()`: Wrapper that estimates immunity for a single imputation
#' sample from imputation through immunity estimation.
#' * `compute_immunity_samples()`: Performs the complete process for multiple imputation samples. The
#' number of samples depends on your chosen `imputation_mode`:
#'   - `'deterministic'`: Fixed at 3 samples (minimum, mean, and maximum aggregations);
#'   - `'stochastic'`: User-specified via the `n_samples` argument;
#'   - `'custom'`: Specify `n_samples` if your custom function is stochastic; otherwise, all samples will yield
#'   identical results.
#' * `summarize_immunity_samples()`: Aggregates immunity estimates across multiple samples (output of
#' `compute_immunity_samples()`) by computing summary statistics including mean, median, quantiles, standard
#' deviation, empirical quantiles, and t-based 95% confidence intervals for the mean.
#'
#' @inheritParams commonParams
#' @inheritParams commonParamsImpute
#' @inheritParams commonParamsShift
#' @inheritParams commonParamsHED
#' @inheritParams commonParamsComputeImmunity
#' @param ri_data As defined in [impute_missing_doses()].
#'
#' @return
#' * `compute_immunity_sample()`: `[data.table]` A single immunity-estimate sample, as returned by
#' [compute_immunity_by_type()] when `per_imm_type = TRUE`, or [compute_immunity()] otherwise.
#' * `compute_immunity_samples()`: `[data.table]` Multiple samples of the previous function, each
#' identified by the `sample` column.
#' * `summarize_immunity_samples()`: `[data.table]` Summary statistics grouped by the requested
#' administrative and time columns, `serotype`, and either `type` or `vaccine`. Statistic columns are
#' `.mean`, `.sd`, `.median`, `.lower` and `.upper` (the empirical 2.5% and 97.5% quantiles), and
#' `.ci95l` and `.ci95u` (t-based 95% confidence limits for the mean). Quantiles describe the sample
#' distribution; the confidence limits describe uncertainty in its mean.
#'
#' @examples
#' \dontshow{
#' # Save the current configuration before this example changes it.
#' # config_pviem() changes the configuration for the whole R session, so an
#' # example must give the user back the configuration they had before it ran.
#' .old_config <- get_pviem_config()
#' }
#' # Map the administrative columns of the bundled datasets
#' config_pviem(admin = c("prov_code", "dist_code"))
#' admin_cols <- c("admin1_code", "admin2_code")
#' neighbors <- get_neighbors(fakeland, admin_cols = admin_cols)
#'
#' # A single immunity sample, from imputation to immunity by type
#' immunity <- withr::with_seed(42, {
#'   compute_immunity_sample(
#'     ri_data = dummy_yearly_ri_data,
#'     efficacy = prep_dummy_efficacy,
#'     neighbors = neighbors,
#'     vs_info = prep_dummy_vs_info,
#'     birth_seasonality = dummy_birth_seasonality
#'   )
#' })
#' head(immunity)
#'
#' # Several samples, after validating all the inputs
#' immunity_samples <- withr::with_seed(42, {
#'   compute_immunity_samples(
#'     ri_data = dummy_yearly_ri_data,
#'     vs_info = prep_dummy_vs_info,
#'     efficacy = prep_dummy_efficacy,
#'     neighbors = neighbors,
#'     n_samples = 3,
#'     birth_seasonality = dummy_birth_seasonality
#'   )
#' })
#' table(immunity_samples$sample)
#'
#' # Summary statistics across samples, by district and year ...
#' head(summarize_immunity_samples(immunity_samples))
#' # ... or by province and year
#' head(summarize_immunity_samples(immunity_samples, by_admin = "prov_code"))
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
#' }
#'
#' @seealso [impute_missing_doses()], [shift_doses()], [handle_extra_doses()], [compute_immunity()],
#' [compute_immunity_by_type()], [compute_shift_prop()], [get_neighbors()], [get_default_sample_pair()],
#' [validate_all_data()], [preprocess_efficacy()], [preprocess_vs_info()], [config_pviem()]
#'
#' @export
#'
compute_immunity_sample <- function(
  ri_data,
  efficacy,
  neighbors,
  ...,
  doses_ratio = deprecated(),
  vs_info = NULL,
  birth_seasonality = NULL,
  shift_prop = NULL,
  sample_pair = NULL,
  imputation_mode = NULL,
  sample_mode = NULL,
  bandwidth = 1.0,
  zero.rm = TRUE,
  .sampler_args = rlang::list2(),
  shift_mode = "full",
  hed_assumption = NULL,
  max_level = 1,
  dd_assumption = NULL,
  vax_imm_type = NULL,
  rho = 0,
  per_imm_type = TRUE,
  quiet = TRUE
) {
  abort_unused_args()

  sample_pair <- sample_pair %||% get_default_sample_pair(ri_data = ri_data)

  if (lifecycle::is_present(doses_ratio)) {
    lifecycle::deprecate_warn(
      when = "0.2.0",
      what = "impute_missing_doses(doses_ratio)",
      details = sprintf(
        "Please combine birth data with column name '%s' to 'ri_data'.",
        pviem_env$col_map$birth
      )
    )
    if (!pviem_env$col_map$birth %in% names(ri_data)) {
      if (pviem_env$col_map$birth %in% names(doses_ratio)) {
        ri_data <- to_dt(ri_data)[
          to_dt(doses_ratio)[, pviem_env$col_map$non_dose_cols, with = FALSE],
          on = pviem_env$col_map$id_cols,
          nomatch = 0L
        ]
      }
    }
  }

  immunity_sample <- ri_data |>
    impute_missing_doses(
      sample_pair = sample_pair,
      imputation_mode = imputation_mode,
      sample_mode = sample_mode,
      bandwidth = bandwidth,
      zero.rm = zero.rm,
      .sampler_args = .sampler_args
    ) |>
    shift_doses(
      shift_prop = shift_prop,
      vs_info = vs_info,
      birth_seasonality = birth_seasonality,
      shift_mode = shift_mode
    ) |>
    handle_extra_doses(
      neighbors = neighbors,
      max_level = max_level,
      hed_assumption = hed_assumption,
      quiet = quiet,
      in_place = TRUE
    ) |>
    compute_immunity(efficacy = efficacy, dd_assumption = dd_assumption)

  if (per_imm_type) {
    immunity_sample |> compute_immunity_by_type(vax_imm_type, rho)
  } else {
    immunity_sample
  }
}

#' @rdname compute_immunity_sample
#' @order 2
#'
#' @param n_samples `[integer(1)]` The number of samples to compute. The default is 1. This argument is
#' used only for `imputation_mode = "stochastic"` and `imputation_mode = "custom"`. Deterministic mode
#' ignores it and always returns the package's fixed minimum, mean, and maximum samples.
#' @param seed `[numeric(1)]` A seed for reproducibility as described in [furrr::furrr_options()].
#'
#' @note
#' When `furrr` package is installed and `plan(multisession)` or friends is set, the
#' `compute_immunity_samples()` will compute the samples in parallel. This makes the computation faster.
#'
#' @export
#'
compute_immunity_samples <- function(
  ri_data,
  live_births = deprecated(),
  vs_info,
  efficacy,
  neighbors,
  ...,
  n_samples = 1,
  birth_seasonality = NULL,
  sample_pair = NULL,
  imputation_mode = NULL,
  sample_mode = NULL,
  bandwidth = 1.0,
  zero.rm = TRUE,
  .sampler_args = rlang::list2(),
  shift_mode = "full",
  hed_assumption = NULL,
  max_level = 1,
  dd_assumption = NULL,
  vax_imm_type = NULL,
  rho = 0,
  per_imm_type = TRUE,
  quiet = TRUE,
  seed = TRUE
) {
  abort_unused_args()

  imputation_mode <- match.arg(imputation_mode, choices = pviem_env$IMPUTATION_MODES)

  use_lb <- FALSE
  if (lifecycle::is_present(live_births)) {
    lifecycle::deprecate_warn(
      when = "0.2.0",
      what = "compute_doses_ratio(live_births)",
      details = "Please include live births data in 'ri_data' instead."
    )
    if (pviem_env$col_map$birth %in% names(ri_data)) {
      rlang::inform(sprintf(
        "birth column ('%s') already exists in 'ri_data'. The live_births argument will be ignored.",
        pviem_env$col_map$birth
      ))
    } else {
      use_lb <- TRUE
    }
  } else if (!pviem_env$col_map$birth %in% names(ri_data)) {
    abort_bad_arg(
      arg = "birth column defined in config_pviem()",
      must = "be present in 'ri_data' when 'live_births' argument is not provided"
    )
  }

  # Data validation
  # TODO: Need to be removed after the birth column is only included in ri_data
  if (use_lb) {
    withr::with_options(list(lifecycle_verbosity = "quiet"), {
      validate_all_data(
        vs_info = vs_info,
        efficacy = efficacy,
        ri_data = ri_data,
        live_births = live_births,
        birth_seasonality = birth_seasonality,
        sample_pair = sample_pair,
        vax_imm_type = vax_imm_type
      )
    })
    ri_data <- to_dt(ri_data)[to_dt(live_births), on = pviem_env$col_map$id_cols, nomatch = 0L]
  } else {
    validate_all_data(
      vs_info = vs_info,
      efficacy = efficacy,
      ri_data = ri_data,
      birth_seasonality = birth_seasonality,
      sample_pair = sample_pair,
      vax_imm_type = vax_imm_type
    )
  }

  # Pre-computations to avoid redundant computations across samples
  sample_pair <- sample_pair %||%
    get_default_sample_pair(ri_data = ri_data)
  shift_prop <- compute_shift_prop(
    vs_info = vs_info,
    admin_info = ri_data,
    birth_seasonality = birth_seasonality
  )

  # Define mapper
  .runner <- function(.x, .f) {
    if (requireNamespace("furrr", quietly = TRUE)) {
      furrr::future_map(
        .x,
        \(x, colmap) {
          pviem_env$col_map <- colmap
          .f(x)
        },
        colmap = pviem_env$col_map, # To update the col_map in each worker
        .options = furrr::furrr_options(seed = seed)
      )
    } else {
      lapply(.x, .f)
    }
  }

  # Run mapper
  samples <- if (imputation_mode != 'deterministic') seq_len(n_samples) else pviem_env$SAMPLE_MODES[[imputation_mode]]
  .runner(samples, \(sample_id) {
    compute_immunity_sample(
      ri_data = ri_data,
      efficacy = efficacy,
      neighbors = neighbors,
      shift_prop = shift_prop,
      # vs_info = vs_info,
      # birth_seasonality = birth_seasonality,
      sample_pair = sample_pair,
      imputation_mode = imputation_mode,
      sample_mode = sample_mode,
      bandwidth = bandwidth,
      zero.rm = zero.rm,
      .sampler_args = .sampler_args,
      shift_mode = shift_mode,
      hed_assumption = hed_assumption,
      max_level = max_level,
      dd_assumption = dd_assumption,
      vax_imm_type = vax_imm_type,
      rho = rho,
      per_imm_type = per_imm_type,
      quiet = quiet
    )[, sample := sample_id]
  }) |>
    data.table::rbindlist()
}


#' @rdname compute_immunity_sample
#'
#' @param immunity_samples `[data.frame]` Immunity estimates samples output from
#' `compute_immunity_samples()`.
#'
#' @param by_admin `[character]` Optional character vector of administrative columns to group
#' by when summarizing immunity samples. When provided, it must be a subset of the administrative
#' columns defined in [config_pviem()]. By default, it groups by all administrative columns
#' defined in [config_pviem()].
#'
#' @param by_time `[character]` Optional character vector of time columns to group by when
#' summarizing immunity samples. When provided, it must be a subset of year and month (if
#' applicable) columns defined in [config_pviem()]. By default, it groups by all time columns
#' defined in [config_pviem()].
#'
#' @note
#' Both `by_admin` and `by_time` arguments can be used together to specify the grouping variables
#' for summarizing immunity samples. If neither is provided, the function will summarize by all
#' administrative and time columns defined in [config_pviem()].
#'
#' @export
#'
summarize_immunity_samples <- function(
  immunity_samples,
  ...,
  by_admin = NULL,
  by_time = NULL
) {
  abort_unused_args()

  if (!rlang::is_empty(by_admin) && !all(by_admin %in% pviem_env$col_map$admin)) {
    abort_bad_arg(
      arg = "'by_admin'",
      must = sprintf(
        "be a subset of '%s'",
        paste(pviem_env$col_map$admin, collapse = "', '")
      )
    )
  }
  if (!rlang::is_empty(by_time) && !all(by_time %in% pviem_env$col_map$time)) {
    abort_bad_arg(
      arg = "'by_time'",
      must = sprintf(
        "be a subset of '%s'",
        paste(pviem_env$col_map$time, collapse = "', '")
      )
    )
  }

  group_cols <- c(
    by_admin %||% pviem_env$col_map$admin,
    by_time %||% pviem_env$col_map$time,
    "serotype",
    names(immunity_samples) %n% c("type", "vaccine") #, pviem_env$col_map$birth
  )
  immun <- immunity_samples[,
    {
      .mean <- mean(immunity_level)
      .sd <- stats::sd(immunity_level)
      .ci95 <- stats::qt(0.975, df = .N - 1) * .sd / sqrt(.N)
      .(
        .mean = .mean,
        .sd = .sd,
        .median = stats::median(immunity_level),
        .lower = stats::quantile(immunity_level, 0.025),
        .upper = stats::quantile(immunity_level, 0.975),
        .ci95l = .mean - .ci95,
        .ci95u = .mean + .ci95
      )
    },
    by = c(group_cols)
  ]
  # data.table::setcolorder(immun, pviem_env$col_map$birth, after = ncol(immun))
  immun
}
