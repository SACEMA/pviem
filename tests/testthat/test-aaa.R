test_that("config_pviem works", {
  .args <- .formal_args(config_pviem)

  expect_no_error(config_pviem())
  expect_no_error(config_pviem(admin = "district", year = "year_col", birth = "births"))
  expect_equal(config_pviem(), pviem_env$col_map[.args])
  expect_equal(
    config_pviem(admin = "district", year = "year_col", birth = "births"),
    pviem_env$col_map[.args]
  )
  expect_equal(
    config_pviem(admin = "district", year = "year_col", birth = "births"),
    list(admin = "district", year = "year_col", month = "month", birth = "births", monthly = FALSE)
  )
  # Setup with monthly = TRUE
  expect_equal(
    config_pviem(monthly = TRUE),
    list(admin = "dist_code", year = "year", month = "month", birth = "live_births", monthly = TRUE)
  )
  # # Check for non-character values
  # expect_error(config_pviem(admin = 123), regexp = "must be character strings", class = 'pviem_bad_arg_error')
  # expect_error(config_pviem(year = 2020), regexp = "must be character strings", class = 'pviem_bad_arg_error')
  # expect_error(config_pviem(month = TRUE), regexp = "must be character strings", class = 'pviem_bad_arg_error')
  # expect_error(
  #   config_pviem(birth = list("live_births")),
  #   regexp = "must be character strings",
  #   class = 'pviem_bad_arg_error'
  # )
  # Check for NULL values
  # expect_no_error(config_pviem(month = NULL))
  expect_error(
    config_pviem(unused_arg = 'value'),
    regexp = "\\bmust be empty\\b.*\\bunused_arg\\b",
    class = 'pviem_unused_arg_error'
  )
  expect_error(
    config_pviem(admin = NULL),
    regexp = "\\bNone\\b.*\\b can be empty or NULL\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    config_pviem(year = NULL),
    regexp = "\\bNone\\b.*\\b can be empty or NULL\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    config_pviem(month = NULL),
    regexp = "\\bNone\\b.*\\b can be empty or NULL\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    config_pviem(birth = NULL),
    regexp = "\\bNone\\b.*\\b can be empty or NULL\\b",
    class = 'pviem_bad_arg_error'
  )
  # Check for length of column names
  expect_no_error(config_pviem(admin = c("province", "district")))
  expect_error(
    config_pviem(year = c("year_col", "month_col")),
    regexp = "must be a single character string",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    config_pviem(month = c("year_col", "month_col")),
    regexp = "must be a single character string",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    config_pviem(birth = c("year_col", "month_col")),
    regexp = "must be a single character string",
    class = 'pviem_bad_arg_error'
  )

  config_pviem() # Reset to default for other tests
})

test_that("with_config, local_config and get_pviem_config work", {
  old_setup <- config_pviem()
  .args <- .formal_args(config_pviem)

  expect_equal(old_setup, get_pviem_config()[.args])
  expect_equal(pviem_env$col_map[.args], get_pviem_config()[.args])

  expect_equal(
    with_config(list(admin = "district"), get_pviem_config()[.args]),
    list(admin = "district", year = "year", month = "month", birth = "live_births", monthly = FALSE)
  )
  # Check that the original setup is correctly restored after with_config() execution
  expect_equal(
    old_setup,
    get_pviem_config()[.args]
  )
  expect_equal(
    with_config(list(admin = "admin_unit"), get_pviem_config()[.args]),
    local({
      local_config(list(admin = "admin_unit"))
      get_pviem_config()[.args]
    })
  )
  # Check that the original setup is correctly restored after local_config() execution
  expect_equal(
    old_setup,
    get_pviem_config()[.args]
  )
  # Check that with_config and local_config correctly modify only the provided setup args
  old_setup2 <- config_pviem(admin = c("admin1", "admin2"), monthly = TRUE)
  expect_equal(
    with_config(list(admin = "state"), get_pviem_config()[.args]),
    list(admin = "state", year = "year", month = "month", birth = "live_births", monthly = TRUE)
  )
  expect_equal(
    old_setup2,
    get_pviem_config()[.args]
  )
  expect_equal(
    with_config(list(admin = "admin_unit"), get_pviem_config()[.args]),
    local({
      local_config(list(admin = "admin_unit"))
      get_pviem_config()[.args]
    })
  )
  expect_equal(
    old_setup2,
    get_pviem_config()[.args]
  )
  config_pviem() # Reset to default for other tests
})
