test_that("Type definition works", {
  expect_no_failure(Type(base = "character"))
  expect_error(Type(), regexp = 'base is required')
  expect_no_failure(Type(base = "character", regex = "^[0-9]+$", description = "numbers"))
  expect_error(Type(base = "character", regex = "^[0-9]+$"), regexp = 'description is required')
  expect_no_failure(Type(base = "character", checker = \(x) TRUE, description = "iid"))
  expect_no_failure(Type(base = "character", checker = \(x) TRUE))
})

test_that("Type validation works", {
  NULL
  expect_match(
    error_handler(Type(base = "numeric"), NULL),
    regexp = "not be NULL"
  )
  # data.frame
  expect_true(
    error_handler(Type(base = "data.frame"), dplyr::tibble(a = 1))
  )
  expect_true(
    error_handler(Type(base = "data.frame"), data.frame(a = NA))
  )
  expect_match(
    error_handler(Type(base = "data.frame"), data.table::data.table()),
    regexp = "not be empty"
  )
  # base type checks
  expect_true(
    error_handler(Type(base = "numeric"), c(1, 2, 3))
  )
  expect_true(
    error_handler(Type(base = "numeric"), 1:3)
  )
  expect_true(
    error_handler(Type(base = "integer"), 1:3)
  )
  expect_match(
    error_handler(Type(base = "integer"), c(1, 2, 3)),
    regexp = "\\binteger\\b.*\\bnot\\b.*\\bnumeric\\b"
  )
  # empty checks
  expect_true(
    error_handler(Type(base = "numeric", can_be_empty = TRUE), numeric())
  )
  expect_match(
    error_handler(Type(base = "numeric"), numeric()),
    regexp = "not be empty"
  )
  # NA checks
  expect_true(
    error_handler(Type(base = "numeric", allow.na = TRUE), c(1:3, NA))
  )
  expect_match(
    error_handler(Type(base = "numeric"), c(1:3, NA)),
    regexp = "not contain NA"
  )
  # list checks
  expect_true(
    error_handler(Type(base = "list", allow.na = TRUE), as.list(c(1:3, NA)))
  )
  expect_match(
    error_handler(Type(base = "list"), as.list(c(1:3, NA))),
    regexp = "not contain NA"
  )
  expect_match(
    error_handler(Type(base = "list", named = TRUE), as.list(c(1:3, NA))),
    regexp = "named list"
  )
  expect_match(
    error_handler(
      Type(base = "list", named = TRUE),
      as.list(c(1:3, NA)) |> rlang::set_names(c("a", "b", "c", "d"))
    ),
    regexp = "not contain NA"
  )
  expect_true(
    error_handler(
      Type(base = "list", allow.na = TRUE, named = TRUE),
      as.list(c(1:3, NA)) |> rlang::set_names(c("a", "b", "c", "d"))
    )
  )
  # check patterns
  expect_true(
    error_handler(
      Type(base = "character", regex = "^[[:alpha:]]$", description = "be one character"),
      c("A", "b", "c", "d")
    )
  )
  expect_true(
    error_handler(
      Type(base = "character", regex = "[a-z]", description = "be one character", ignore.case = TRUE),
      c("A", "b", "c", "d")
    )
  )
  expect_match(
    error_handler(
      Type(base = "character", regex = "[a-z]", description = "be one character"),
      c("A", "b", "c", "d")
    ),
    regexp = "must be one character"
  )
  expect_match(
    error_handler(
      Type(base = "character", regex = "^[1-9]$", description = "be one digit number in [1-9]"),
      c(1:3, "d")
    ),
    regexp = "must be one digit number"
  )
  expect_match(
    error_handler(
      Type(base = "character", regex = "^[1-9]$", description = "be one digit number in [1-9]"),
      c(0:2, "3")
    ),
    regexp = "must be one digit number"
  )
  expect_match(
    error_handler(
      Type(base = "character", regex = "^[0-9]$", description = "be one digit number in [0-9]"),
      c(0:2, "13")
    ),
    regexp = "must be one digit number"
  )
  expect_true(
    error_handler(
      Type(base = "character", regex = "^[0-9]$", description = "be one digit number in [0-9]"),
      c(0:2, "1")
    )
  )
  # check with functions
  expect_true(
    error_handler(
      Type(base = c("integer", "numeric"), checker = \(x) if (!rlang::is_integerish(x)) "be whole number"),
      c(0:2)
    )
  )
  expect_match(
    error_handler(
      Type(base = c("integer", "numeric"), checker = \(x) if (!rlang::is_integerish(x)) "be whole number"),
      c(0:2, 1.2)
    ),
    regexp = "must be whole number"
  )
  expect_match(
    error_handler(
      Type(base = c("integer", "numeric"), checker = \(x, y) if (!all(x > y)) "be greater than y"),
      x = c(0:2, 1.2),
      y = 1.5
    ),
    regexp = "must be greater than y"
  )
})
