test_that("Doses ratio calculation works", {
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
  dose_ids <- names(doses) |> setdiff(c("dist_code", "year")) # Doses id only
  sample_pair <- get_default_sample_pair(dose_ids)

  expect_warning(
    compute_doses_ratio(doses, live_births),
    class = "warn_sample_pair"
  )
  expect_snapshot(waldo::compare(
    doses %>%
      left_join(live_births, by = c("dist_code", "year")) %>%
      mutate(dose1 = dose1 / live_births, dose2 = dose2 / live_births),
    compute_doses_ratio(doses, live_births, sample_pair)
  ))
})

test_that("Bootstrapping doses works", {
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
  dose_ids <- names(doses) |> setdiff(c("dist_code", "year")) # Doses id only
  sample_pair <- get_default_sample_pair(dose_ids)
  doses_ratio <- compute_doses_ratio(doses, live_births, sample_pair)

  expect_snapshot({
    set.seed(123)
    impute_missing_doses(doses, doses_ratio, sample_pair, imputation_mode = "stochastic", sample_mode = "uniform")
  })
  expect_false(
    impute_missing_doses(doses, doses_ratio, sample_pair, imputation_mode = "stochastic", sample_mode = "uniform") |>
      anyNA()
  )
  expect_error(
    impute_missing_doses(doses, doses_ratio, sample_pair, imputation_mode = "custom"),
    'sample_mode must be provided'
  )
  expect_error(
    impute_missing_doses(doses, doses_ratio, sample_pair, imputation_mode = "custom", sample_mode = "mean"),
    "sample_mode must be a function"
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
    "should be a positive value"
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
    "might be too small"
  )

  # Deprecated function
  expect_warning(
    boot_doses(doses, doses_ratio, sample_pair, sample_mode = "uniform"),
    "deprecated"
  )
  expect_error(
    boot_doses(doses, doses_ratio, sample_pair, sample_mode = "normal") |> suppressWarnings(),
    "only 'uniform' sample_mode is supported"
  )
})
