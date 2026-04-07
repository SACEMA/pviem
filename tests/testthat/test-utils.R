test_that("get_default_sample_pair works", {
  dcodes = paste0("D", 1:3)
  ri_data <- tidyr::expand_grid(
    dist_code = c('D0', 'D1', 'D2'),
    year = 2015:2016
  ) |>
    dplyr::mutate(
      VaxA0 = c(400, 200, 250, 300, 150, 200),
      VaxA1 = c(NA, 100, 300, 400, NA, 150),
      VaxB1 = c(300, 300, 350, 350, 200, 250),
      VaxB2 = c(250, 350, NA, 250, 250, 350),
      live_births = c(400, 450, 350, 400, 300, 400)
    )
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose = c('VaxA0', 'VaxA1', 'VaxB1', 'VaxB2'),
    age = c(0, .5, .2, 1.5)
  )

  expect_error(
    get_default_sample_pair(ri_data, c('VaxA0', 'VaxB2')),
    regexp = "\\bmust be empty\\b.*\\bVaxA0\\b",
    class = 'pviem_unused_arg_error'
  )
  expect_error(
    get_default_sample_pair(ri_data, unused_arg = c('VaxA0', 'VaxB2')),
    regexp = "\\bmust be empty\\b.*\\bunused_arg\\b",
    class = 'pviem_unused_arg_error'
  )
  expect_error(
    get_default_sample_pair(ri_data = NULL),
    class = 'pviem_bad_arg_error'
  )
  expect_warning(
    expect_equal(
      list(VaxA0 = pviem_env$col_map$birth, VaxB2 = pviem_env$col_map$birth),
      get_default_sample_pair(c('VaxA0', 'VaxB2'))
    ),
    regexp = "\\bri_data\\b.*\\bpositional|positional\\b.*\\bri_data\\b",
    class = 'lifecycle_warning_deprecated'
  )
  expect_equal(
    list(VaxA1 = pviem_env$col_map$birth, VaxB2 = pviem_env$col_map$birth),
    get_default_sample_pair(ri_data) # Positional
  )
  expect_equal(
    list(VaxA1 = pviem_env$col_map$birth, VaxB2 = pviem_env$col_map$birth),
    get_default_sample_pair(ri_data = ri_data) # Named
  )
  expect_equal(
    get_default_sample_pair(ri_data = ri_data, dose_names = c('VaxA0', 'VaxB2')),
    get_default_sample_pair(ri_data = ri_data, dose_names = c('VaxB2'))
  )
  expect_equal(
    get_default_sample_pair(ri_data = ri_data, dose_names = c('VaxA1', 'VaxB2')),
    get_default_sample_pair(ri_data = ri_data, dose_names = names(ri_data))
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

test_that("to_dt works", {
  df <- data.frame(
    a = 1:3,
    b = c("x", "y", "z")
  )
  dt <- as.data.table(df)

  expect_invisible(to_dt(data.table::copy(df), in_place = TRUE))

  expect_snapshot(waldo::compare(df, to_dt(df)))
  expect_snapshot(waldo::compare(dt, to_dt(df)))
  expect_snapshot(waldo::compare(dt, to_dt(dt)))
  expect_snapshot(waldo::compare(to_dt(df), to_dt(dt)))

  expect_snapshot(
    waldo::compare(df, to_dt(data.table::copy(df), in_place = TRUE)) # in place
  )
  expect_snapshot(
    waldo::compare(df, to_dt(df, copy = TRUE, in_place = TRUE)) # copy
  )
})

test_that(".join_admin_cols works", {
  config_pviem(admin = c("admin1", "admin2"))

  admin_data <- tidyr::expand_grid(
    admin1 = paste0("P", 1:2),
    admin2 = paste0("D", 1:3),
    year = 2015:2016
  )
  expect_length(.join_admin_cols(admin_data), n = 12)
  expect_length(.join_admin_cols(admin_data, .unique = TRUE), n = 6)
  expect_error(.join_admin_cols(admin_data |> dplyr::select(admin1))) # Due to config_pviem admin columns
  expect_length(.join_admin_cols(admin_data |> dplyr::select(admin1), admin_cols = "admin1"), n = 12)
  expect_length(
    .join_admin_cols(admin_data |> dplyr::select(admin1), , admin_cols = "admin1", .unique = TRUE),
    n = 2
  )
  expect_snapshot(.join_admin_cols(admin_data, .unique = TRUE))

  config_pviem() # Reset setup to avoid side effects on other tests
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
