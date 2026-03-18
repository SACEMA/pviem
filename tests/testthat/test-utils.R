test_that("setup_pviem works", {
  expect_no_error(setup_pviem())
  expect_no_error(setup_pviem(admin = "district", year = "year_col", birth = "births"))
  expect_equal(setup_pviem(), pviem_env$col_map)
  expect_equal(setup_pviem(admin = "district", year = "year_col", birth = "births"), pviem_env$col_map)
  # Check for non-character values
  expect_error(setup_pviem(admin = 123), regexp = "must be character strings", class = 'pviem_bad_arg_error')
  expect_error(setup_pviem(year = 2020), regexp = "must be character strings", class = 'pviem_bad_arg_error')
  expect_error(setup_pviem(month = TRUE), regexp = "must be character strings", class = 'pviem_bad_arg_error')
  expect_error(
    setup_pviem(birth = list("live_births")),
    regexp = "must be character strings",
    class = 'pviem_bad_arg_error'
  )
  # Check for NULL values
  expect_no_error(setup_pviem(month = NULL))
  expect_error(setup_pviem(admin = NULL), regexp = "must not be NULL", class = 'pviem_bad_arg_error')
  expect_error(setup_pviem(year = NULL), regexp = "must not be NULL", class = 'pviem_bad_arg_error')
  expect_error(setup_pviem(birth = NULL), regexp = "must not be NULL", class = 'pviem_bad_arg_error')
  # Check for length of column names
  expect_no_error(setup_pviem(admin = c("province", "district")))
  expect_error(
    setup_pviem(year = c("year_col", "month_col")),
    regexp = "must be a single character string or NULL",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    setup_pviem(month = c("year_col", "month_col")),
    regexp = "must be a single character string or NULL",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    setup_pviem(birth = c("year_col", "month_col")),
    regexp = "must be a single character string or NULL",
    class = 'pviem_bad_arg_error'
  )

  setup_pviem() # Reset to default for other tests
})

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

test_that("check_type works", {
  expect_true(
    check_type(c(1, 2, 3), "numeric")
  )
  expect_match(
    check_type(c(1, 2, 3), "integer"),
    regexp = "must be of type 'integer'; not 'numeric'"
  )
  expect_match(
    check_type(c(1, '2', NA), "numeric"),
    regexp = "must be of type 'numeric'; not 'character'"
  )
  expect_true(
    check_type(c(1, 2, 3), c("integer", "numeric"))
  )
  expect_true(
    # For number with many digits which will in scientific notation
    check_type(c(10000000000, .0000002, 3), "numeric")
  )
  # Ensure default values are used
  expect_equal(
    check_type(
      c(1, 2, NA),
      "numeric",
      patt = NULL,
      check_fn = NULL,
      description = NULL,
      nullable = FALSE,
      can_be_empty = FALSE,
      allow.na = FALSE,
      ignore.case = FALSE
    ),
    check_type(c(1, 2, NA), "numeric")
  )
  # Everything but TRUE is FALSE for logical parameters
  expect_equal(
    check_type(
      c(1, 2, NA),
      "numeric",
      patt = NULL,
      check_fn = NULL,
      description = NULL,
      nullable = NULL,
      can_be_empty = NULL,
      allow.na = NULL,
      ignore.case = NULL
    ),
    check_type(c(1, 2, NA), "numeric")
  )
  # Check for NULL
  expect_true(
    check_type(NULL, "numeric", nullable = TRUE)
  )
  expect_match(
    check_type(NULL, "numeric"),
    regexp = "must not be NULL"
  )
  # Check for NA
  expect_true(
    check_type(c(1, 2, NA), "numeric", allow.na = TRUE)
  )
  expect_match(
    check_type(c(1, 2, NA), "numeric"),
    regexp = "must not contain NA"
  )
  expect_match(
    # Logical case the type for vector with all NA is logical and deal with that
    check_type(c(NA, NA, NA), "logical", allow.na = TRUE),
    regexp = "must not contain NA"
  )
  expect_equal(
    # When NA everywhere, the type doesn't matter
    check_type(c(NA, NA, NA), "character", allow.na = TRUE),
    check_type(c(NA, NA, NA), "logical", allow.na = TRUE)
  )
  # Check for empty
  expect_true(
    check_type(numeric(), "numeric", can_be_empty = TRUE)
  )
  expect_match(
    check_type(numeric(), "numeric"),
    regexp = "must not be empty"
  )
  expect_match(
    check_type(character(), "numeric"),
    regexp = "must not be empty and should be of type 'numeric'; not 'character'"
  )
  # Check for pattern
  expect_true(
    check_type(c("a", "b", "c"), "character", patt = "^[a-z]$")
  )
  expect_match(
    check_type(c("1", "b", "c"), "character", patt = "^[a-z]$", description = "must match pattern '^[a-z]$'"),
    regexp = "must match pattern"
  )
  ## check for ignore.case
  expect_true(
    check_type(
      c("s", "A", "c"),
      "character",
      patt = "^[a-z]$",
      description = "must match pattern",
      ignore.case = TRUE
    )
  )
  expect_match(
    check_type(
      c("s", "A", "c"),
      "character",
      patt = "^[a-z]$",
      description = "must match pattern",
      ignore.case = 'non_true_value'
    ),
    regexp = "must match pattern"
  )
  # check for check_fn
  expect_true(
    check_type(c("1", "b", "c"), "character", check_fn = \(x) all(nchar(x) == 1), description = "must be of length 1")
  )
  expect_match(
    check_type(c("12", "b", "c"), "character", check_fn = \(x) all(nchar(x) == 1), description = "must be of length 1"),
    regexp = "must be of length 1"
  )
  expect_true(
    check_type(
      c(1, 2, 3, 4.00),
      pviem_env$PATTERNS$integer$base,
      check_fn = \(x) all(as.integer(x) == x),
      description = "must be integer"
    )
  )
  expect_match(
    check_type(
      c(1, 2, 3, 4.01),
      pviem_env$PATTERNS$integer$base,
      check_fn = \(x) all(as.integer(x) == x),
      description = "must be integer"
    ),
    regexp = "must be integer"
  )
})

test_that("get check and make pattern work", {
  # get_pattern
  expect_equal(
    get_pattern("integer"),
    pviem_env$PATTERNS$integer
  )
  expect_equal(
    get_pattern("integer", which = "base"),
    pviem_env$PATTERNS$integer$base
  )
  expect_equal(
    get_pattern("integer", which = "base"),
    pviem_env$PATTERNS$integer$base
  )
  expect_equal(
    get_pattern("efficacy_type", which = "regex", exact = FALSE),
    pviem_env$PATTERNS$efficacy_type$regex
  )
  expect_equal(
    get_pattern("efficacy_type", which = "regex", exact = TRUE),
    sprintf("^(%s)$", pviem_env$PATTERNS$efficacy_type$regex)
  )
  expect_equal(
    # Everything but TRUE is FALSE for exact
    get_pattern("efficacy_type", exact = NULL),
    pviem_env$PATTERNS$efficacy_type
  )
  expect_equal(
    # its regex in NULL
    get_pattern("numeric", exact = TRUE),
    pviem_env$PATTERNS$numeric
  )
  expect_equal(
    # For regex and description as function
    get_pattern("dose", vaccine = c("OPV", "IPV")),
    {
      patt <- pviem_env$PATTERNS$dose
      patt$regex <- patt$regex(c("OPV", "IPV"))
      patt$description <- patt$description(c("OPV", "IPV"))
      patt
    }
  )
  expect_equal(
    # For regex and description as function
    get_pattern("dose", vaccine = c("OPV", "IPV"), exact = TRUE),
    {
      patt <- pviem_env$PATTERNS$dose
      patt$regex <- sprintf("^(%s)$", patt$regex(c("OPV", "IPV")))
      patt$description <- patt$description(c("OPV", "IPV"))
      patt
    }
  )
  expect_equal(
    # For regex as function
    get_pattern("dose", which = "regex", vaccine = c("OPV", "IPV")),
    pviem_env$PATTERNS$dose$regex(c("OPV", "IPV"))
  )
  expect_null(
    # check for non-existing pattern
    get_pattern("some_pattern", exact = TRUE)
  )
  expect_null(
    # check for non-existing pattern
    get_pattern("integer", which = "some_component", exact = TRUE)
  )
  expect_null(
    # check for non-existing pattern
    get_pattern("some_pattern", which = "some_component", exact = TRUE)
  )

  # make_pattern
  expect_equal(
    make_pattern(1:3),
    "1|2|3"
  )
  expect_equal(
    make_pattern(c("a", "b", "c")),
    "a|b|c"
  )
  expect_equal(
    make_pattern(c("a", "b", "c"), exact = TRUE),
    "^(a|b|c)$"
  )
  expect_equal(
    make_pattern(c("a", "b", "c"), exact = FALSE),
    "a|b|c"
  )
  expect_equal(
    make_pattern(c("a", "b", "c"), exact = 'non_true_value'),
    "a|b|c"
  )
  expect_equal(
    # Test for duplicates
    make_pattern(c("a", "b", "c", "a", "b", "a")),
    make_pattern(c("a", "b", "c"))
  )
  expect_null(
    # Test for null
    make_pattern(NULL)
  )

  # check_pattern
  expect_true(
    check_pattern(sample(5), "[0-9]")
  )
  expect_false(
    check_pattern(c(1:3, NA), "[0-9]")
  )
  expect_true(
    check_pattern(c(1:3, NA), "[0-9]", allow.na = TRUE)
  )
  expect_equal(
    check_pattern(c(1:3, NA), "[0-9]"),
    check_pattern(c(1:3, NA), "[0-9]", allow.na = FALSE)
  )
  expect_true(
    check_pattern(c(NA, NA, NA), "[0-9]", allow.na = TRUE)
  )
})
