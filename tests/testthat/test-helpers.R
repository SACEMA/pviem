test_that(".joint_prob works", {
  expect_equal(
    .joint_prob(.4, .4, 1),
    .4
  )
  expect_equal(
    .joint_prob(1, .4, .2),
    .4
  )
  expect_equal(
    # If one of the prob is 1, the joint prob is the other prob no matter rho
    .joint_prob(1, .4, .2),
    .joint_prob(1, .4, .6)
  )
  expect_equal(
    .joint_prob(.4, .4, 0),
    .16
  )
  expect_equal(
    .joint_prob(.5, .4, 0),
    .5 * .4
  )
  expect_equal(
    .joint_prob(.5, .4, .2),
    .5 * .4 + .2 * sqrt(.5 * .5 * .4 * .6)
  )
  expect_equal(
    .joint_prob(.1, .8, .5),
    .1
  )
})

test_that(".create_corr_matrix_from_vector works", {
  expect_equal(
    .create_corr_matrix_from_vector(numeric(0), 1),
    matrix(1)
  )
  expect_equal(
    .create_corr_matrix_from_vector(.4, 2),
    matrix(c(1, .4, .4, 1), nrow = 2, ncol = 2)
  )
  expect_equal(
    .create_corr_matrix_from_vector(c(.4, .5, .25), 3),
    matrix(c(1, .4, .5, .4, 1, .25, .5, .25, 1), nrow = 3, ncol = 3)
  )
  expect_equal(
    .create_corr_matrix_from_vector(c(.4, .5, .25, .6, .1, .2), 4),
    matrix(c(c(1, .4, .5, .25), c(.4, 1, .6, .1), c(.5, .6, 1, .2), c(.25, .1, .2, 1)), nrow = 4, ncol = 4)
  )

  expect_error(
    .create_corr_matrix_from_vector(c(.4, .5, .25, .6, .1, .2), 3),
    regexp = 'unique pairs of events',
    class = 'pviem_bad_arg_error'
  )
})

test_that(".joint_prob_multiple works", {
  expect_equal(
    .joint_prob_multiple(.5, .2),
    .5
  )
  expect_equal(
    .joint_prob_multiple(.5, .2),
    .joint_prob_multiple(.5, 0)
  )
  expect_equal(
    .joint_prob_multiple(c(.5, .4), matrix(c(1, .2, .2, 1), nrow = 2, ncol = 2)),
    .joint_prob(.5, .4, .2)
  )
  expect_equal(
    .joint_prob_multiple(c(.5, .4, .3), matrix(c(1, .2, .2, .2, 1, .2, .2, .2, 1), nrow = 3, ncol = 3)),
    .joint_prob(.joint_prob(.5, .4, .2), .3, .2)
  )
  expect_equal(
    .joint_prob_multiple(c(.5, .4, .6), matrix(c(1, .2, .3, .2, 1, .4, .3, .4, 1), nrow = 3, ncol = 3)),
    .joint_prob(.joint_prob(.5, .4, .2), .6, (.3 + .4) / 2)
  )
})

test_that("calculate_multi_immunity works", {
  expect_equal(
    calculate_multi_immunity(.5, .2),
    .5
  )
  expect_equal(
    calculate_multi_immunity(.5, .2),
    calculate_multi_immunity(.5, 0)
  )
  expect_equal(
    calculate_multi_immunity(c(.5, .4), .2),
    .5 + .4 - .joint_prob(.5, .4, .2)
  )
  expect_equal(
    calculate_multi_immunity(c(.5, .4, .3), .2),
    (.5 + .4 + .3 - (.joint_prob(.5, .4, .2) + .joint_prob(.5, .3, .2) + .joint_prob(.4, .3, .2))) +
      .joint_prob_multiple(c(.5, .4, .3), matrix(c(1, .2, .2, .2, 1, .2, .2, .2, 1), nrow = 3, ncol = 3))
  )
  expect_equal(
    calculate_multi_immunity(c(.5, .4, .3), c(.2, .3, .4)),
    (.5 + .4 + .3 - (.joint_prob(.5, .4, .2) + .joint_prob(.5, .3, .3) + .joint_prob(.4, .3, .4))) +
      .joint_prob_multiple(c(.5, .4, .3), matrix(c(1, .2, .3, .2, 1, .4, .3, .4, 1), nrow = 3, ncol = 3))
  )
  expect_equal(
    calculate_multi_immunity(c(.5, .4, .3), matrix(c(1, .2, .3, .2, 1, .4, .3, .4, 1), nrow = 3, ncol = 3)),
    (.5 + .4 + .3 - (.joint_prob(.5, .4, .2) + .joint_prob(.5, .3, .3) + .joint_prob(.4, .3, .4))) +
      .joint_prob_multiple(c(.5, .4, .3), matrix(c(1, .2, .3, .2, 1, .4, .3, .4, 1), nrow = 3, ncol = 3))
  )

  expect_error(
    calculate_multi_immunity(numeric(0), .2),
    regexp = 'at least one',
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    calculate_multi_immunity(1.2, .2),
    regexp = "\\b(?:immunity_vector\\b.*\\bbetween 0 and 1|between 0 and 1\\b.*\\bimmunity_vector)\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    calculate_multi_immunity(c(-.2, .3), .2),
    regexp = "\\b(?:immunity_vector\\b.*\\bbetween 0 and 1|between 0 and 1\\b.*\\bimmunity_vector)\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    calculate_multi_immunity(c(.2, .3), 1.2),
    regexp = "\\b(?:rho_matrix\\b.*\\bbetween 0 and 1|between 0 and 1\\b.*\\brho_matrix)\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    calculate_multi_immunity(c(.2, .3), data.frame(ab = .2, ac = .3, bc = .5)),
    regexp = "\\brho_matrix\\b.*\\bcorrelation matrix or a single numeric value\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    calculate_multi_immunity(c(.2, .3), matrix(c(1, .2, .3, .2, 1, .4))),
    regexp = "\\brho_matrix\\b.*\\bdimension\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    calculate_multi_immunity(c(.2, .3), matrix(c(1, .2, .3, .2, 1, .4, .3, .2, 1))),
    regexp = "\\brho_matrix\\b.*\\bsymetric matrix\\b",
    class = 'pviem_bad_arg_error'
  )
})
