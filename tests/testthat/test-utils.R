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

test_that("operators work", {
  expect_equal(
    c(1, 2, 3) %u% c(2, 3, 4),
    c(1, 2, 3, 4)
  )
  expect_equal(
    # Same for the others
    c(1, 1, 2, 3) %u% c(2, 3, 4),
    c(1, 2, 3) %u% c(2, 3, 4)
  )
  expect_equal(
    c(1, 2, 3) %n% c(2, 3, 4),
    c(2, 3)
  )
  expect_equal(
    c(1, 2, 3) %//% c(2, 3, 4),
    1
  )
})

test_that("is_between works", {
  expect_true(
    c(1, 2, 3, 2, 5) |> is_between(1, 5) |> all()
  )
  expect_false(
    c(1, 2, 3, 2, 5) |> is_between(6, 10) |> all()
  )
  expect_equal(
    c(8, 1, 2, 3, 0, 4, 7) |> is_between(4, 10) |> which(),
    c(1, 6, 7)
  )
})

test_that("is_consecutive works", {
  expect_true(
    c(1, 2, 3, 4, 5) |> is_consecutive()
  )
  expect_false(
    c(1, 2, 3, 2, 5) |> is_consecutive()
  )
  expect_false(
    c(1, 1, 2, 3, 4) |> is_consecutive()
  )
})
