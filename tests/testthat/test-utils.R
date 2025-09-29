test_that("get_default_sample_pair works", {
  dcodes = paste0("D", 1:3)
  doses <- data.frame(
    dist_code = rep(dcodes, each = 4),
    year = rep(2014:2017, times = 3),
    dose1 = c(50, 60, NA, 70, NA, 0, 90, 100, 0, 110, NA, 40),
    dose2 = c(30, 80, 40, NA, 50, 60, 70, 50, 0, 90, 0, 60)
  )
  expected <- list(dose1 = 'live_births', dose2 = 'live_births')

  expect_error(get_default_sample_pair(), class = 'pviem_bad_arg_error')
  expect_warning(
    get_default_sample_pair(ri_data = doses),
    class = "warn_sample_pair"
  )
  expect_equal(
    expected,
    get_default_sample_pair(dose_names = c('dose1', 'dose2'))
  )
  expect_equal(
    get_default_sample_pair(dose_names = c('dose1', 'dose2')),
    get_default_sample_pair(ri_data = doses) |> suppressWarnings()
  )
})
