test_that("Doses ratio calculation works (compute_doses_ratio)", {
  dcodes = paste0("D", 1:3)
  doses <- data.frame(
    dist_code = rep(dcodes, each = 4),
    year = rep(2014:2017, times = 3),
    dose1 = c(50, 60, NA, 70, NA, 0, 90, 100, 0, 110, NA, 40),
    dose2 = c(30, 80, 40, NA, 50, 60, 70, 50, 0, 90, 0, 60)
  )
  live_births <- data.frame(
    dist_code = rep(dcodes, each = 4),
    year = rep(2014:2017, times = 3),
    live_births = c(100, 120, 130, 140, 80, 0, 150, 160, 50, 110, 120, 130)
  )
  dose_ids <- names(doses) %//% pviem_env$col_map$id_cols # Doses id only
  doses_lb <- doses %>%
    left_join(live_births, by = pviem_env$col_map$id_cols)
  sample_pair <- get_default_sample_pair(dose_ids)

  expect_warning(
    expect_warning(
      compute_doses_ratio(doses, live_births),
      regexp = "\\blive_births\\b.*\\bdeprecated\\b"
    ),
    class = "warn_sample_pair"
  )
  expect_message(
    expect_warning(
      compute_doses_ratio(doses_lb, live_births, sample_pair = sample_pair),
      regexp = "\\blive_births\\b.*\\bdeprecated\\b"
    ),
    regexp = "\\bbirth\\b.*\\balready exists\\b"
  )
  expect_error(
    compute_doses_ratio(doses, sample_pair = sample_pair),
    regexp = "\\bbirth\\b.*\\bmust be present\\b",
    class = "pviem_bad_arg_error"
  )
  expect_snapshot(waldo::compare(
    doses_lb %>%
      mutate(dose1 = dose1 / live_births, dose2 = dose2 / live_births),
    compute_doses_ratio(doses_lb, sample_pair = sample_pair)
  ))
  expect_snapshot(waldo::compare(
    doses_lb %>%
      mutate(dose1 = dose1 / live_births) %>%
      select(-dose2),
    compute_doses_ratio(doses_lb, sample_pair = sample_pair['dose1'])
  ))
})

test_that("Bootstrapping doses works", {
  withr::local_seed(123)

  dcodes <- paste0("D", 1:3)
  doses <- data.frame(
    dist_code = rep(dcodes, each = 4),
    year = rep(2014:2017, times = 3),
    dose1 = c(50, 60, NA, 70, NA, 0, 90, 100, 0, 110, NA, 40),
    dose2 = c(30, 80, 40, NA, 50, 60, 70, 50, 0, 90, 0, 60)
  )
  live_births <- data.frame(
    dist_code = rep(dcodes, each = 4),
    year = rep(2014:2017, times = 3),
    live_births = c(100, 120, 130, 140, 80, 0, 150, 160, 50, 110, 120, 130)
  )
  doses_lb <- doses %>%
    left_join(live_births, by = pviem_env$col_map$id_cols)
  dose_ids <- names(doses) %//% c("dist_code", "year") # Doses id only
  sample_pair <- get_default_sample_pair(dose_ids)
  doses_ratio <- compute_doses_ratio(doses_lb, sample_pair = sample_pair)

  expect_snapshot(impute_missing_doses(
    doses,
    doses_ratio,
    sample_pair,
    imputation_mode = "stochastic",
    sample_mode = "uniform"
  ))
  expect_snapshot(impute_missing_doses(
    doses,
    doses_ratio,
    sample_pair,
    imputation_mode = "stochastic",
    sample_mode = "position"
  ))
  expect_snapshot(impute_missing_doses(
    doses,
    doses_ratio,
    sample_pair,
    imputation_mode = "stochastic",
    sample_mode = "gaussian"
  ))
  expect_snapshot(waldo::compare(
    impute_missing_doses(
      doses,
      doses_ratio,
      sample_pair,
      imputation_mode = "deterministic",
      sample_mode = "mean"
    ),
    impute_missing_doses(
      doses,
      doses_ratio,
      sample_pair,
      imputation_mode = "custom",
      sample_mode = \(r, na_idx, notnull_idx) mean(r[notnull_idx])
    )
  ))
  expect_snapshot(waldo::compare(
    impute_missing_doses(
      doses,
      doses_ratio,
      sample_pair,
      imputation_mode = "deterministic"
    ),
    impute_missing_doses(
      doses,
      doses_ratio,
      sample_pair,
      imputation_mode = "deterministic",
      sample_mode = "mean"
    )
  ))
  expect_snapshot(waldo::compare(
    withr::with_preserve_seed(impute_missing_doses(
      doses,
      doses_ratio,
      sample_pair,
      imputation_mode = "stochastic"
    )),
    withr::with_preserve_seed(impute_missing_doses(
      doses,
      doses_ratio,
      sample_pair,
      imputation_mode = "stochastic",
      sample_mode = "uniform"
    ))
  ))
  expect_snapshot(waldo::compare(
    doses_lb |> arrange(dplyr::across(all_of(pviem_env$col_map$time))),
    impute_missing_doses(
      doses,
      doses_ratio,
      sample_pair,
      imputation_mode = "custom",
      sample_mode = \(r, na_idx, notnull_idx) mean(r[notnull_idx])
    ),
    max_diffs = Inf
  ))
  expect_false(
    impute_missing_doses(
      doses,
      doses_ratio,
      sample_pair,
      imputation_mode = "deterministic",
      sample_mode = "mean"
    ) |>
      anyNA()
  )
  expect_error(
    impute_missing_doses(
      doses,
      doses_ratio,
      sample_pair,
      imputation_mode = "deterministic",
      sample_mode = "gaussian"
    ),
    regexp = "should be one of"
  )
  expect_error(
    impute_missing_doses(
      doses,
      doses_ratio,
      sample_pair,
      imputation_mode = "custom"
    ),
    regexp = "\\bcustom\\b.*\\bsample_mode\\b.*\\bfunction\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    impute_missing_doses(
      doses,
      doses_ratio,
      sample_pair,
      imputation_mode = "custom",
      sample_mode = "mean"
    ),
    regexp = "\\bcustom\\b.*\\bsample_mode\\b.*\\bfunction\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    impute_missing_doses(
      doses,
      doses_ratio,
      sample_pair,
      bandwidth = 0,
      imputation_mode = "stochastic",
      sample_mode = 'gaussian'
    ),
    regexp = "\\bbandwidth\\b.*\\bpositive\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_warning(
    impute_missing_doses(
      doses,
      doses_ratio,
      sample_pair,
      bandwidth = 0.1,
      imputation_mode = "stochastic",
      sample_mode = 'gaussian'
    ),
    regexp = "\\bbandwidth\\b.*\\btoo small\\b",
    class = 'pviem_small_bandwidth_warn'
  )
  #--- Test custom when both ri_data and doses_ratio have birth column
  expect_snapshot(waldo::compare(
    impute_missing_doses(
      doses,
      doses_ratio,
      sample_pair,
      imputation_mode = "custom",
      sample_mode = \(r, na_idx, notnull_idx) mean(r[notnull_idx])
    ),
    impute_missing_doses(
      doses_lb,
      doses_ratio,
      sample_pair,
      imputation_mode = "custom",
      sample_mode = \(r, na_idx, notnull_idx) mean(r[notnull_idx])
    ),
    max_diffs = Inf
  ))
})
