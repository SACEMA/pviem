test_that("setup_pviem works", {
  expect_no_error(setup_pviem())
  expect_no_error(setup_pviem(admin = "district", year = "year_col", birth = "births"))
  expect_equal(setup_pviem(), pviem_env$col_map)
  expect_equal(setup_pviem(admin = "district", year = "year_col", birth = "births"), pviem_env$col_map)
  # # Check for non-character values
  # expect_error(setup_pviem(admin = 123), regexp = "must be character strings", class = 'pviem_bad_arg_error')
  # expect_error(setup_pviem(year = 2020), regexp = "must be character strings", class = 'pviem_bad_arg_error')
  # expect_error(setup_pviem(month = TRUE), regexp = "must be character strings", class = 'pviem_bad_arg_error')
  # expect_error(
  #   setup_pviem(birth = list("live_births")),
  #   regexp = "must be character strings",
  #   class = 'pviem_bad_arg_error'
  # )
  # Check for NULL values
  # expect_no_error(setup_pviem(month = NULL))
  expect_error(
    setup_pviem(admin = NULL),
    regexp = "\\bNone\\b.*\\b can be empty or NULL\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    setup_pviem(year = NULL),
    regexp = "\\bNone\\b.*\\b can be empty or NULL\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    setup_pviem(month = NULL),
    regexp = "\\bNone\\b.*\\b can be empty or NULL\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    setup_pviem(birth = NULL),
    regexp = "\\bNone\\b.*\\b can be empty or NULL\\b",
    class = 'pviem_bad_arg_error'
  )
  # Check for length of column names
  expect_no_error(setup_pviem(admin = c("province", "district")))
  expect_error(
    setup_pviem(year = c("year_col", "month_col")),
    regexp = "must be a single character string",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    setup_pviem(month = c("year_col", "month_col")),
    regexp = "must be a single character string",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    setup_pviem(birth = c("year_col", "month_col")),
    regexp = "must be a single character string",
    class = 'pviem_bad_arg_error'
  )

  setup_pviem() # Reset to default for other tests
})
