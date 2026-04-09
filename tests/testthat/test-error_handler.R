test_that("abort_non_consecutive_time works", {
  local_config(list(admin = c("admin1", "admin2"), monthly = TRUE)) # Set up required

  data <- tidyr::expand_grid(
    admin1 = c('A1', 'A2'),
    admin2 = c('D0', 'D1'),
    year = 2015:2018,
    month = 1:12
  ) |>
    as.data.table()

  expect_true(abort_non_consecutive_time(data, "ri_data"))
  # Allow first year to start from month > 1
  expect_true(abort_non_consecutive_time(data[!(year == min(year) & month < 6)], "ri_data"))
  # Allow last year to end at month < 12
  expect_true(abort_non_consecutive_time(data[!(year == max(year) & month > 6)], "ri_data"))
  # Years in between must be complete
  expect_error(
    data.table::copy(data)[!(year == 2016 & month < 6)] |>
      abort_non_consecutive_time("ri_data"),
    regexp = "[nN]on-consecutive\\b.*\\byear",
    class = "pviem_non_consecutive_time_error"
  )
  expect_error(
    data.table::copy(data)[!(year == 2016 & month > 6)] |>
      abort_non_consecutive_time("ri_data"),
    regexp = "[nN]on-consecutive\\b.*\\byear",
    class = "pviem_non_consecutive_time_error"
  )
  expect_error(
    data.table::copy(data)[year != 2017] |>
      abort_non_consecutive_time("ri_data"),
    regexp = "[nN]on-consecutive\\b.*\\byear",
    class = "pviem_non_consecutive_time_error"
  )
  expect_error(
    data.table::copy(data)[month != 7] |>
      abort_non_consecutive_time("ri_data"),
    regexp = "[nN]on-consecutive\\b.*\\bmonth",
    class = "pviem_non_consecutive_time_error"
  )
  expect_error(
    data.table::copy(data)[, year := data.table::fifelse(year == 2015, 2010, year)] |>
      abort_non_consecutive_time("ri_data"),
    regexp = "[nN]on-consecutive\\b.*\\byear",
    class = "pviem_non_consecutive_time_error"
  )
  expect_error(
    data.table::copy(data)[, month := data.table::fifelse(month == 2, 3, month)] |>
      abort_non_consecutive_time("ri_data"),
    regexp = "[nN]on-consecutive\\b.*\\bmonth",
    class = "pviem_non_consecutive_time_error"
  )
})
