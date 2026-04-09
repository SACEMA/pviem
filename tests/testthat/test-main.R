test_that("compute_immunity_sample works", {
  withr::local_seed(42)
  withr::local_options(pviem.shuffle = FALSE)

  dose_names <- c("VaxA0", "VaxA1", "VaxB1", "VaxB2")
  dcodes <- c('D0', 'D1', 'D2')
  ri_data <- tidyr::expand_grid(dist_code = dcodes, year = 2015:2016) |>
    dplyr::mutate(
      VaxA0 = c(400, 200, 250, 300, 150, 200),
      VaxA1 = c(150, 100, 300, 400, 200, 150),
      VaxB1 = c(300, 300, 350, 350, 200, 250),
      VaxB2 = c(250, 350, 200, 250, 250, 350),
      live_births = c(400, 450, 350, 400, 300, 400)
    )
  efficacy <- dplyr::tibble(
    vaccine = rep(c("VaxA", "VaxB"), times = c(8, 6)),
    vaccine_type = rep(c("VaxA-type1", "VaxA-type2", "VaxB-type1", "VaxB-type2"), times = c(4, 4, 4, 2)),
    serotype = c(rep(c("Sero1", "Sero2"), times = 3, each = 2), rep("Sero2", 2)),
    dose = c(rep(c("VaxA0", "VaxA1"), 4), rep(c("VaxB1", "VaxB2"), 3)),
    efficacy = c(0.45, 0.7, 0.6, 0.84, 0.5, 0.75, 0.5, 0.75, 0.6, 0.9, 0.6, 0.9, 0.6, 0.8),
    from = c(rep(NA, 4), rep(2016, 4), rep(NA, 6)),
    to = c(rep(2015, 4), rep(NA, 10))
  )
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose = dose_names,
    age = c(0, .5, .6, 1.5)
  )
  birth_seasonality <- tidyr::expand_grid(
    dist_code = dcodes,
    month = seq_len(12)
  ) |>
    dplyr::mutate(live_births = stats::runif(12 * length(dcodes)))
  shift_prop <- compute_shift_prop(vs_info = vs_info, birth_seasonality = birth_seasonality)
  # live_births <- tidyr::expand_grid(dist_code = dcodes, year = 2015:2016) |>
  #   dplyr::mutate(live_births = c(400, 450, 350, 400, 300, 400))

  sample_pair <- get_default_sample_pair(ri_data = ri_data, dose_names = dose_names)
  doses_ratio <- compute_doses_ratio(ri_data = ri_data, sample_pair = sample_pair) |> suppressWarnings()
  neighbors <- list(
    D0 = list(c('D1', 'D2')),
    D1 = list('D0', 'D2'),
    D2 = list('D0', 'D1')
  )
  vax_imm_type <- list('VaxA' = c("mucosal", "humoral"), 'VaxB' = "humoral")

  #--- Check that unused arguments throw errors
  expect_error(
    compute_immunity_sample(
      ri_data = ri_data,
      efficacy = efficacy,
      neighbors = neighbors,
      unused_arg = 'something'
    ),
    regexp = "\\bmust be empty\\b.*\\bunused_arg\\b",
    class = 'pviem_unused_arg_error'
  )
  expect_error(
    compute_immunity_samples(
      ri_data = ri_data,
      efficacy = efficacy,
      neighbors = neighbors,
      unused_arg = 'something'
    ),
    regexp = "\\bmust be empty\\b.*\\bunused_arg\\b",
    class = 'pviem_unused_arg_error'
  )
  expect_error(
    summarize_immunity_samples(
      unused_arg = 'something'
    ),
    regexp = "\\bmust be empty\\b.*\\bunused_arg\\b",
    class = 'pviem_unused_arg_error'
  )
  #--- Dose ratio deprecated
  lifecycle::expect_deprecated(
    compute_immunity_sample(
      ri_data = ri_data,
      efficacy = efficacy,
      neighbors = neighbors,
      doses_ratio = doses_ratio,
      shift_prop = shift_prop,
      vax_imm_type = vax_imm_type
    ),
    regexp = "doses_ratio"
  )
  #--- Compute immunity sample
  expect_error(
    compute_immunity_sample(
      ri_data = ri_data,
      shift_prop = shift_prop,
      efficacy = efficacy,
      neighbors = neighbors,
      max_level = 2,
      sample_pair = sample_pair,
      imputation_mode = "deterministic",
      sample_mode = "means", # <- mean, not means
      bandwidth = 1.0,
      zero.rm = TRUE,
      shift_mode = "full",
      hed_assumption = "redistribute",
      dd_assumption = "organised",
      vax_imm_type = vax_imm_type,
      rho = 0,
      per_imm_type = TRUE,
      quiet = TRUE
    ),
    regexp = "should be one of"
  )

  expect_snapshot(waldo::compare(
    compute_immunity_sample(
      ri_data = ri_data,
      shift_prop = shift_prop,
      efficacy = efficacy,
      neighbors = neighbors,
      max_level = 2,
      sample_pair = sample_pair,
      imputation_mode = "deterministic", # stochastic or "deterministic"
      sample_mode = "mean",
      bandwidth = 1.0, # Only used if sample_mode is "gaussian"
      zero.rm = TRUE,
      shift_mode = "full",
      hed_assumption = "redistribute",
      dd_assumption = "organised",
      vax_imm_type = vax_imm_type,
      rho = 0,
      per_imm_type = TRUE,
      quiet = TRUE
    ),
    compute_immunity_sample(
      ri_data = ri_data,
      shift_prop = shift_prop,
      efficacy = efficacy,
      neighbors = neighbors,
      max_level = 2,
      sample_pair = sample_pair,
      imputation_mode = "custom", # stochastic or "deterministic"
      sample_mode = \(r, na_idx, notnull_idx) mean(r[notnull_idx]),
      bandwidth = 1.0, # Only used if sample_mode is "gaussian"
      zero.rm = TRUE,
      shift_mode = "full",
      hed_assumption = "redistribute",
      dd_assumption = "organised",
      vax_imm_type = vax_imm_type,
      rho = 0,
      per_imm_type = TRUE,
      quiet = TRUE
    )
  ))
  expect_snapshot(waldo::compare(
    compute_immunity_sample(
      ri_data = ri_data,
      shift_prop = shift_prop,
      efficacy = efficacy,
      neighbors = neighbors,
      max_level = 2,
      sample_pair = sample_pair,
      imputation_mode = "deterministic", # stochastic or "deterministic"
      sample_mode = "mean",
      bandwidth = 1.0, # Only used if sample_mode is "gaussian"
      zero.rm = TRUE,
      shift_mode = "full",
      hed_assumption = "redistribute",
      dd_assumption = "organised",
      vax_imm_type = vax_imm_type,
      rho = 0,
      per_imm_type = FALSE,
      quiet = TRUE
    ),
    compute_immunity_sample(
      ri_data = ri_data,
      shift_prop = shift_prop,
      efficacy = efficacy,
      neighbors = neighbors,
      max_level = 2,
      sample_pair = sample_pair,
      imputation_mode = "custom", # stochastic or "deterministic"
      sample_mode = \(r, na_idx, notnull_idx) mean(r[notnull_idx]),
      bandwidth = 1.0, # Only used if sample_mode is "gaussian"
      zero.rm = TRUE,
      shift_mode = "full",
      hed_assumption = "redistribute",
      dd_assumption = "organised",
      vax_imm_type = vax_imm_type,
      rho = 0,
      per_imm_type = FALSE,
      quiet = TRUE
    )
  ))
  expect_snapshot(
    compute_immunity_sample(
      ri_data = ri_data,
      shift_prop = shift_prop,
      efficacy = efficacy,
      neighbors = neighbors,
      max_level = 2,
      sample_pair = sample_pair,
      imputation_mode = "stochastic", # stochastic or "deterministic"
      sample_mode = "gaussian",
      bandwidth = 1.0, # Only used if sample_mode is "gaussian"
      zero.rm = TRUE,
      shift_mode = "full",
      hed_assumption = "redistribute",
      dd_assumption = "organised",
      vax_imm_type = vax_imm_type,
      rho = 0,
      per_imm_type = FALSE,
      quiet = TRUE
    ) |>
      dplyr::tibble()
  )

  #--- Compute immunity multiple samples
  expect_snapshot(
    compute_immunity_samples(
      n_samples = 2,
      ri_data = ri_data,
      birth_seasonality = birth_seasonality,
      vs_info = vs_info,
      efficacy = efficacy,
      neighbors = neighbors,
      max_level = 2,
      sample_pair = sample_pair,
      imputation_mode = "stochastic", # stochastic or "deterministic"
      sample_mode = "position",
      bandwidth = 1.0, # Only used if sample_mode is "gaussian"
      zero.rm = TRUE,
      shift_mode = "full",
      hed_assumption = "redistribute",
      dd_assumption = "organised",
      vax_imm_type = vax_imm_type,
      rho = 0,
      per_imm_type = TRUE,
      quiet = TRUE,
      seed = 42
    ) |>
      dplyr::tibble()
  )
  expect_snapshot(
    compute_immunity_samples(
      n_samples = 2,
      ri_data = ri_data,
      birth_seasonality = birth_seasonality,
      vs_info = vs_info,
      efficacy = efficacy,
      neighbors = neighbors,
      max_level = 2,
      sample_pair = sample_pair,
      imputation_mode = "deterministic", # stochastic or "deterministic"
      sample_mode = "mean",
      bandwidth = 1.0, # Only used if sample_mode is "gaussian"
      zero.rm = TRUE,
      shift_mode = "full",
      hed_assumption = "redistribute",
      dd_assumption = "organised",
      vax_imm_type = vax_imm_type,
      rho = 0,
      per_imm_type = TRUE,
      quiet = TRUE,
      seed = 42
    ) |>
      dplyr::tibble()
  )
  expect_snapshot(
    compute_immunity_samples(
      n_samples = 2,
      ri_data = ri_data,
      birth_seasonality = birth_seasonality,
      vs_info = vs_info,
      efficacy = efficacy,
      neighbors = neighbors,
      max_level = 2,
      sample_pair = sample_pair,
      imputation_mode = "custom", # stochastic or "deterministic"
      sample_mode = \(r, na_idx, notnull_idx) mean(r[notnull_idx]),
      bandwidth = 1.0, # Only used if sample_mode is "gaussian"
      zero.rm = TRUE,
      shift_mode = "full",
      hed_assumption = "redistribute",
      dd_assumption = "organised",
      vax_imm_type = vax_imm_type,
      rho = 0,
      per_imm_type = TRUE,
      quiet = TRUE,
      seed = 42
    ) |>
      dplyr::tibble()
  )

  #--- Summarize immunity samples
  expect_snapshot(
    compute_immunity_samples(
      n_samples = 2,
      ri_data = ri_data,
      birth_seasonality = birth_seasonality,
      vs_info = vs_info,
      efficacy = efficacy,
      neighbors = neighbors,
      max_level = 2,
      sample_pair = sample_pair,
      imputation_mode = "stochastic", # stochastic or "deterministic"
      sample_mode = "gaussian",
      bandwidth = 1.0, # Only used if sample_mode is "gaussian"
      zero.rm = TRUE,
      shift_mode = "full",
      hed_assumption = "redistribute",
      dd_assumption = "organised",
      vax_imm_type = vax_imm_type,
      rho = 0,
      per_imm_type = TRUE,
      quiet = TRUE,
      seed = 42
    ) |>
      summarize_immunity_samples() |>
      dplyr::tibble()
  )
  expect_snapshot(
    compute_immunity_samples(
      n_samples = 2,
      ri_data = ri_data,
      birth_seasonality = birth_seasonality,
      vs_info = vs_info,
      efficacy = efficacy,
      neighbors = neighbors,
      max_level = 2,
      sample_pair = sample_pair,
      imputation_mode = "stochastic", # stochastic or "deterministic"
      sample_mode = "gaussian",
      bandwidth = 1.0, # Only used if sample_mode is "gaussian"
      zero.rm = TRUE,
      shift_mode = "full",
      hed_assumption = "redistribute",
      dd_assumption = "organised",
      vax_imm_type = vax_imm_type,
      rho = 0,
      per_imm_type = TRUE,
      quiet = TRUE,
      seed = 42
    ) |>
      summarize_immunity_samples() |>
      dplyr::tibble()
  )
})
