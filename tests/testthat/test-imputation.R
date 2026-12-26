test_that("impute_missing_doses works", {
  withr::local_seed(123)

  dcodes <- paste0("D", 1:3)
  doses <- data.frame(
    dist_code = rep(dcodes, each = 4),
    year = rep(2014:2017, times = 3),
    dose1 = c(50, 60, NA, 70, NA, 0, 90, 100, 0, 110, NA, 40),
    dose2 = c(30, 80, 40, NA, 50, 60, 70, 50, 0, 90, 0, 60),
    live_births = c(100, 120, 130, 140, 80, 0, 150, 160, 50, 110, 120, 130)
  )
  sample_pair <- get_default_sample_pair(ri_data = doses)

  #--- Silent as doses data contains birth column
  expect_silent(impute_missing_doses(doses))
  #--- Error when unamed optional args found in ...
  expect_error(
    impute_missing_doses(doses, sample_pair),
    regexp = "\\bmust be empty\\b.*\\bsample_pair\\b",
    class = 'pviem_unused_arg_error'
  )
  expect_error(
    impute_missing_doses(doses |> dplyr::select(-live_births)),
    regexp = "\\bbirth column\\b.*\\bmust be present\\b",
    class = 'pviem_bad_arg_error'
  )

  expect_snapshot(impute_missing_doses(
    doses,
    sample_pair = sample_pair,
    imputation_mode = "stochastic",
    sample_mode = "uniform"
  ))
  expect_snapshot(impute_missing_doses(
    doses,
    sample_pair = sample_pair,
    imputation_mode = "stochastic",
    sample_mode = "position"
  ))
  expect_snapshot(impute_missing_doses(
    doses,
    sample_pair = sample_pair,
    imputation_mode = "stochastic",
    sample_mode = "gaussian"
  ))
  expect_snapshot(waldo::compare(
    impute_missing_doses(
      doses,
      sample_pair = sample_pair,
      imputation_mode = "deterministic",
      sample_mode = "mean"
    ),
    impute_missing_doses(
      doses,
      sample_pair = sample_pair,
      imputation_mode = "custom",
      sample_mode = \(r, na_idx, notnull_idx) mean(r[notnull_idx])
    )
  ))
  #--- Test default sample_mode
  expect_snapshot(waldo::compare(
    impute_missing_doses(
      doses,
      sample_pair = sample_pair,
      imputation_mode = "deterministic"
    ),
    impute_missing_doses(
      doses,
      sample_pair = sample_pair,
      imputation_mode = "deterministic",
      sample_mode = "mean"
    )
  ))
  expect_snapshot(waldo::compare(
    withr::with_preserve_seed(impute_missing_doses(
      doses,
      sample_pair = sample_pair,
      imputation_mode = "stochastic"
    )),
    withr::with_preserve_seed(impute_missing_doses(
      doses,
      sample_pair = sample_pair,
      imputation_mode = "stochastic",
      sample_mode = "uniform"
    ))
  ))
  expect_snapshot(waldo::compare(
    doses |> dplyr::arrange(dplyr::across(all_of(pviem_env$col_map$time))),
    impute_missing_doses(
      doses,
      sample_pair = sample_pair,
      imputation_mode = "custom",
      sample_mode = \(r, na_idx, notnull_idx) mean(r[notnull_idx])
    ),
    max_diffs = Inf
  ))
  expect_false(
    impute_missing_doses(
      doses,
      sample_pair = sample_pair,
      imputation_mode = "deterministic",
      sample_mode = "mean"
    ) |>
      anyNA()
  )
  expect_error(
    impute_missing_doses(
      doses,
      sample_pair = sample_pair,
      imputation_mode = "deterministic",
      sample_mode = "gaussian"
    ),
    regexp = "should be one of"
  )
  expect_error(
    impute_missing_doses(
      doses,
      sample_pair = sample_pair,
      imputation_mode = "custom"
    ),
    regexp = "\\bcustom\\b.*\\bsample_mode\\b.*\\bfunction\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    impute_missing_doses(
      doses,
      sample_pair = sample_pair,
      imputation_mode = "custom",
      sample_mode = "mean"
    ),
    regexp = "\\bcustom\\b.*\\bsample_mode\\b.*\\bfunction\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    impute_missing_doses(
      doses,
      sample_pair = sample_pair,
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
      sample_pair = sample_pair,
      bandwidth = 0.1,
      imputation_mode = "stochastic",
      sample_mode = 'gaussian'
    ),
    regexp = "\\bbandwidth\\b.*\\btoo small\\b",
    class = 'pviem_small_bandwidth_warn'
  )
  #--- Test custom with sample_pair not provided
  expect_snapshot(waldo::compare(
    withr::with_preserve_seed(impute_missing_doses(
      doses,
      sample_pair = sample_pair
    )),
    withr::with_preserve_seed(impute_missing_doses(doses)),
    max_diffs = Inf
  ))
})
