test_that("vectors check works", {
  # # Core vector type (not meant to be used directly)
  # expect_match(checker(get_type("vec"), list()), regexp = 'vector.*not.*list', perl = TRUE)
  # expect_match(checker(get_type("vec"), data.frame()), regexp = 'vector.*not.*data.frame', perl = TRUE)
  # Numeric vector
  expect_match(checker(get_type("num"), list()), regexp = 'vector.*not list', perl = TRUE)
  expect_match(checker(get_type("num"), character()), regexp = 'numeric.*not character', perl = TRUE)
  expect_match(checker(get_type("num"), character(1)), regexp = 'numeric.*not character', perl = TRUE)
  expect_true(checker(get_type("num"), NULL, null.ok = TRUE))
  expect_match(checker(get_type("num"), NULL), regexp = 'must not be NULL', perl = TRUE)
  expect_true(checker(get_type("num"), vector()))
  expect_true(checker(get_type("num"), numeric()))
  expect_true(checker(get_type("num"), numeric(), len = 0))
  expect_match(checker(get_type("num"), numeric(), len = 1), regexp = 'vector of length 1.*not empty', perl = TRUE)
  expect_match(checker(get_type("num"), numeric(2), len = 0), regexp = 'empty vector.*not of length 2', perl = TRUE)
  expect_true(checker(get_type("num"), c(1, 4, 2.4)))
  expect_true(checker(get_type("num"), c(1L, 4L, 2L)))
  expect_match(checker(get_type("num"), c(1L, NA, 2L), na.ok = FALSE), regexp = 'not contain NA', perl = TRUE)
  expect_true(checker(get_type("num"), c(1L, NA, 2L), na.ok = TRUE))
  expect_true(checker(get_type("num"), c(NA, NA, NA), na.ok = TRUE))
  expect_match(checker(get_type("num"), c(NA, NA, NA), na.ok = FALSE), regexp = 'not contain NA', perl = TRUE)
  expect_match(
    checker(get_type("num"), c(NA_character_, NA, NA), na.ok = TRUE),
    regexp = 'numeric.*character',
    perl = TRUE
  )
  # Integer vector
  expect_match(checker(get_type("int"), list()), regexp = 'vector.*not list', perl = TRUE)
  expect_match(checker(get_type("int"), character()), regexp = 'integer.*not character', perl = TRUE)
  expect_match(checker(get_type("int"), character(1)), regexp = 'integer.*not character', perl = TRUE)
  expect_true(checker(get_type("int"), c(1L, 4L, 2L)))
  expect_true(checker(get_type("int"), c(1, 4, 2)))
  expect_match(checker(get_type("int"), c(1, 4, 2.4)), regexp = 'integer.*not numeric', perl = TRUE)
  expect_match(
    checker(get_type("int"), c(NA_character_, NA, NA), na.ok = TRUE),
    regexp = 'integer.*character',
    perl = TRUE
  )
  # Character vector
  expect_match(checker(get_type("chr"), list()), regexp = 'vector.*not list', perl = TRUE)
  expect_match(checker(get_type("chr"), numeric()), regexp = 'character.*not numeric', perl = TRUE)
  expect_match(checker(get_type("chr"), numeric(1)), regexp = 'character.*not numeric', perl = TRUE)
  expect_true(checker(get_type("chr"), character()))
  expect_true(checker(get_type("chr"), character(5)))
  ## Factors
  expect_true(checker(get_type("chr"), factor(c("a", "b", "c")), factor.ok = TRUE))
  expect_true(checker(get_type("chr"), factor(c("a", "b", "c")), factor.ok = FALSE))
  expect_true(checker(get_type("chr"), factor(c(1, 2, 3)), factor.ok = TRUE))
  expect_true(checker(get_type("chr"), factor(c('1', '2', '3')), factor.ok = TRUE))
  expect_match(
    checker(get_type("chr"), factor(c(1, 2, 3)), factor.ok = FALSE),
    regexp = 'character.*not integer',
    perl = TRUE
  )
  expect_match(
    checker(get_type("chr"), factor(c('1', '2.3', '3')), factor.ok = FALSE),
    regexp = 'character.*not numeric',
    perl = TRUE
  )
  # Subset of allowed values
  expect_match(checker(get_type("subset"), c(1, 2), set = c(1, 2, 3)), regexp = 'character.*numeric', perl = TRUE)
  expect_error(
    checker(get_type("subset"), c(1, 2), set = c(1, 2, 3), base = 'num'),
    regexp = 'one of.*chr.*int'
  )
  expect_true(checker(get_type("subset"), c(1, 2), set = c(1, 2, 3), base = 'int'))
  expect_match(checker(get_type("subset"), c(1, 2, 3), set = c(1, 2, 4), base = 'int'), regexp = 'subset', perl = TRUE)
  expect_true(checker(get_type("subset"), c(1, 2, NA), set = c(1, 2, 4), base = 'int'))
  expect_match(
    checker(get_type("subset"), c(1, 2, NA), set = c(1, 2, 4), base = 'int', na.ok = FALSE),
    regexp = 'must not contain NA',
    perl = TRUE
  )
  expect_match(
    checker(get_type("subset"), c(1, 2.1, NA), set = c(1, 2, 4), base = 'int', na.ok = FALSE),
    regexp = 'integer.*not numeric',
    perl = TRUE
  )
  expect_true(
    checker(get_type("subset"), c(1, 2, NA), set = c(1, 2, 4), base = 'int', len = 3)
  )
  expect_match(
    checker(get_type("subset"), c(1, 2, NA), set = c(1, 2, 4), base = 'int', len = 2),
    regexp = 'vector of length 2.*not.*3',
    perl = TRUE
  )
  # Pattern check
  expect_match(
    checker(get_type("pattern"), c(1, 2), pattern = "^[a-z]+$"),
    regexp = 'character.*not numeric',
    perl = TRUE
  )
  expect_true(checker(get_type("pattern"), c("a", "b"), pattern = "^[a-z]+$"))
  expect_match(
    checker(get_type("pattern"), c("a", "B"), pattern = "^[a-z]+$"),
    regexp = 'match the regex pattern',
    perl = TRUE
  )
  expect_true(checker(get_type("pattern"), c("a", "B"), pattern = "^[a-z]+$", ignore.case = TRUE), )
  expect_true(checker(get_type("pattern"), c("OPV1", "OPV2"), fixed = "OPV"))
  expect_match(
    checker(get_type("pattern"), c("OPV1", "IPV2"), fixed = "OPV"),
    regexp = 'match the fixed string',
    perl = TRUE
  )
})

test_that("list check works", {
  # List type
  expect_match(checker(get_type("list_"), numeric()), regexp = 'must be a list', perl = TRUE)
  expect_true(checker(get_type("list_"), list()))
  expect_match(checker(get_type("list_"), data.frame()), regexp = 'must be a list', perl = TRUE)
  expect_true(checker(get_type("list_"), list(1, "a", list())))
  # Dictionary type for list
  ## Names and values
  expect_match(checker(get_type("dict"), numeric()), regexp = 'dictionary', perl = TRUE)
  expect_true(checker(get_type("dict"), list())) # An empty list can be considered a dict
  expect_match(checker(get_type("dict"), data.frame()), regexp = 'dictionary', perl = TRUE)
  expect_true(checker(get_type("dict"), list(a = 1, b = "a", c = list())))
  expect_match(
    checker(get_type("dict"), list(a = 1, "a", c = list())),
    regexp = 'dictionary',
    perl = TRUE
  )
  expect_match(
    checker(
      get_type("dict"),
      list(a = 1, b = "a", c = list()),
      reqs = list(
        g1 = list(names = c("a", "b"), value_type = list(type = get_type("num"))),
        g2 = list(names = "c", value_type = list(type = get_type("list_")))
      )
    )$g1,
    regexp = "[Vv]alue.*name.*'b'.*numeric",
    perl = TRUE
  )
  expect_match(
    checker(
      get_type("dict"),
      list(a = 1, b = "a", c = list()),
      reqs = list(
        g1 = list(names = c("a", "b"), value_type = list(type = get_type("num"))),
        g2 = list(value_type = list(type = get_type("list_"))) # No names specified, so should
        # apply to all names that are not included in any other req, which includes 'c'. This
        # should give the same result as the previous test
      )
    )$g1,
    regexp = "[Vv]alue.*name.*'b'.*numeric",
    perl = TRUE
  )
  expect_match(
    checker(
      get_type("dict"),
      list(a = 1, b = "a", c = list()),
      reqs = list(
        g1 = list(value_type = list(type = get_type("num"))), # This is now the one with no
        # names specified. Same result as the previous two tests
        g2 = list(names = "c", value_type = list(type = get_type("list_")))
      )
    )$g1,
    regexp = "[Vv]alue.*name.*'b'.*numeric",
    perl = TRUE
  )
  expect_match(
    checker(
      get_type("dict"),
      list(a = 1, b = "a", c = list()),
      reqs = list(
        list(value_type = list(type = get_type("num"))) # No names specified, so should apply to all names.
      )
    )[[1]],
    regexp = "[Vv]alue.*name.*'b'.*'c'.*numeric",
    perl = TRUE
  )
  expect_true(
    checker(
      get_type("dict"),
      list(a = 1, b = c(3, 2), c = 1.3),
      reqs = list(
        list(value_type = list(type = get_type("num"))) # No names specified, so should apply to all names.
      )
    )
  )
  expect_match(
    checker(
      get_type("dict"),
      list(a = 1, b = "a", c = list()),
      reqs = list(
        g1 = list(
          names = c("a", "b"),
          name_type = list(type = get_type("subset"), set = c("a", "c", "d")), # 'b' is not in the set of allowed names
          value_type = list(type = get_type("num"))
        ),
        g2 = list(names = "c", value_type = list(type = get_type("list_")))
      )
    )$g1 |>
      paste(collapse = " "),
    regexp = "[Nn]ame.*subset.*a, c, d\\b.*\\b[Vv]alue.*name.*'b'.*numeric",
    perl = TRUE
  )
  expect_true(
    checker(
      get_type("dict"),
      list(a = 1, b = 3, c = list()),
      reqs = list(
        g1 = list(
          names = c("a", "b"),
          name_type = list(type = get_type("subset"), set = c("a", "b", "d")),
          value_type = list(type = get_type("num"))
        ),
        g2 = list(names = "c", value_type = list(type = get_type("list_")))
      )
    )
  )
  ## Missing/unrecognized names
  expect_match(
    checker(
      get_type("dict"),
      list(a = 1, b = "a"),
      reqs = list(
        g1 = list(
          names = c("a", "b"),
          name_type = list(type = get_type("subset"), set = c("a", "c", "d")), # 'b' is not in the set of allowed names
          value_type = list(type = get_type("num"))
        ),
        g2 = list(names = "c", value_type = list(type = get_type("list_")))
      )
    ) |>
      unlist() |>
      paste(collapse = " "),
    regexp = "[Mm]issing.*\\bc\\b.*[Nn]ame.*subset.*a, c, d\\b.*\\b[Vv]alue.*name.*'b'.*numeric",
    perl = TRUE
  )
  expect_match(
    checker(
      get_type("dict"),
      list(a = 1, b = "a", c = list(), d = 1.3), # 'd' is unrecognized
      reqs = list(
        g1 = list(
          names = c("a", "b"),
          name_type = list(type = get_type("subset"), set = c("a", "c", "d")), # 'b' is not in the set of allowed names
          value_type = list(type = get_type("num"))
        ),
        g2 = list(names = "c", value_type = list(type = get_type("list_")))
      )
    ) |>
      unlist() |>
      paste(collapse = " "),
    regexp = "[Uu]nrecognized.*\\bd\\b.*[Nn]ame.*subset.*a, c, d\\b.*\\b[Vv]alue.*name.*'b'.*numeric",
    perl = TRUE
  )
  expect_match(
    checker(
      get_type("dict"),
      list(a = 1, b = "a", d = 1.3), # 'c' is missing and 'd' is unrecognized
      reqs = list(
        g1 = list(
          names = c("a", "b"),
          name_type = list(type = get_type("subset"), set = c("a", "c", "d")), # 'b' is not in the set of allowed names
          value_type = list(type = get_type("num"))
        ),
        g2 = list(names = "c", value_type = list(type = get_type("list_")))
      )
    ) |>
      unlist() |>
      paste(collapse = " "),
    regexp = "[Mm]issing.*\\bc\\b.*[Uu]nrecognized.*\\bd\\b.*[Nn]ame.*subset.*a, c, d\\b.*\\b[Vv]alue.*name.*'b'.*numeric",
    perl = TRUE
  )
})

test_that("data frame check works", {
  # List type
  expect_match(checker(get_type("df"), numeric()), regexp = 'must be a data.frame', perl = TRUE)
  expect_match(checker(get_type("df"), list()), regexp = 'must be a data.frame', perl = TRUE)
  expect_true(checker(get_type("df"), data.frame()))
  expect_match(checker(get_type("df"), data.frame(), empty.ok = FALSE), regexp = 'must not be empty', perl = TRUE)
  expect_true(checker(get_type("df"), data.frame(a = 1, b = "a", c = 4L)))
  # Dictionary type for data frame
  ## The same examples as for dict in list checks work
  expect_match(
    checker(
      get_type("df"),
      data.frame(a = 1, b = "a", c = 4L),
      reqs = list(
        g1 = list(names = c("a", "b"), value_type = list(type = get_type("num"))),
        g2 = list(names = "c", value_type = list(type = get_type("int")))
      )
    )$g1,
    regexp = "[Vv]alue.*column.*'b'.*numeric",
    perl = TRUE
  )
  expect_match(
    checker(
      get_type("df"),
      data.frame(a = 1, b = "a", d = 4L), # 'c' is missing and 'd' is unrecognized
      reqs = list(
        g1 = list(
          names = c("a", "b"),
          name_type = list(type = get_type("subset"), set = c("a", "c", "d")), # 'b' is not in the set of allowed names
          value_type = list(type = get_type("num"))
        ),
        g2 = list(names = "c", value_type = list(type = get_type("list_")))
      )
    ) |>
      unlist() |>
      paste(collapse = " "),
    regexp = "[Mm]issing.*\\bc\\b.*[Uu]nrecognized.*\\bd\\b.*[Cc]olumn.*subset.*a, c, d\\b.*\\b[Vv]alue.*column.*'b'.*numeric",
    perl = TRUE
  )
})

test_that("custom type check works", {
  type <- set_type(
    type = "num",
    .base = "num",
    .args = list(lower = 0, upper = 1),
    description = "be between 0 and 1"
  )
  expect_true(do.call(checker, c(list(x = 0.5), type)))
  expect_match(do.call(checker, c(list(x = 1.5), type)), regexp = 'be between 0 and 1', perl = TRUE)
  expect_match(do.call(checker, c(list(x = '1.5'), type)), regexp = 'numeric.*not character', perl = TRUE)
})
