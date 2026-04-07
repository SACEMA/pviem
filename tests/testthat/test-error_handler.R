test_that("abort_non_consecutive_time works", {
  config_pviem(admin = c("admin1", "admin2"), monthly = TRUE) # Set up required

  data <- tidyr::expand_grid(
    admin1 = c('A1', 'A2'),
    admin2 = c('D0', 'D1'),
    year = 2015:2016,
    month = 1:3
  ) |>
    as.data.table()

  expect_true(abort_non_consecutive_time(data, "ri_data"))
  expect_error(
    data.table::copy(data)[, year := data.table::fifelse(year == 2015, 2010, year)] |>
      abort_non_consecutive_time("ri_data"),
    regexp = "\\byear\\b.*\\bnon-consecutive\\b|\\bnon-consecutive\\b.*\\byear\\b",
    class = "pviem_non_consecutive_time_error"
  )
  expect_error(
    data.table::copy(data)[, month := data.table::fifelse(month == 2, 3, month)] |>
      abort_non_consecutive_time("ri_data"),
    regexp = "\\bmonth\\b.*\\bnon-consecutive\\b|\\bnon-consecutive\\b.*\\bmonth\\b",
    class = "pviem_non_consecutive_time_error"
  )

  config_pviem() # Reset setup to default for other tests
})
