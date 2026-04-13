test_that("distribute_doses works", {
  withr::local_seed(42)

  expect_equal(
    9000,
    distribute_doses(9000, pop_size = 10000, dd_assumption = "organised")
  )
  expect_equal(
    c(5000, 4000),
    distribute_doses(c(4000, 9000), pop_size = 10000, dd_assumption = "organised")
  )
  expect_equal(
    c(2000, 2000, 1000, 4000),
    distribute_doses(c(4000, 9000, 5000, 7000), pop_size = 10000, dd_assumption = "organised")
  )
  expect_equal(
    # Should I clip doses? For now NO as this is an internal function and I always give the right input
    distribute_doses(c(4000, 9000, 5000, 7000), pop_size = 10000, dd_assumption = "organised"),
    distribute_doses(c(4000, 9000, 5000, 7000), pop_size = 5000, dd_assumption = "organised")
  )
  expect_snapshot(
    distribute_doses(c(4000, 9000, 5000, 7000), pop_size = 10000, dd_assumption = "random")
  )

  expect_error(
    distribute_doses(c(4000, 9000, 5000, 7000), dd_assumption = "random"),
    regexp = 'must be provided',
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    distribute_doses(c(4000, 9000, 5000, 7000), 10000, dd_assumption = "unknown"),
    regexp = 'organised'
  )
})

test_that("immunity estimation (by vaccine or immunity type) works", {
  withr::local_seed(42)

  ri_data <- tidyr::expand_grid(dist_code = c("D0", "D1", "D2"), year = 2015:2016) |>
    dplyr::mutate(
      VaxA0 = c(400, 200, 250, 300, 150, 200),
      VaxA1 = c(150, 100, 300, 400, 200, 150),
      VaxB1 = c(300, 300, 350, 350, 200, 250),
      VaxB2 = c(250, 350, 200, 250, 250, 350),
      live_births = c(400, 450, 350, 400, 300, 400)
    )
  efficacy <- dplyr::tibble(
    vaccine = rep(c("VaxA", "VaxB"), times = c(8, 9)),
    vaccine_type = rep(
      c("VaxA-type1", "VaxA-type2", "VaxB-type1", "VaxB-type2"),
      times = c(4, 4, 6, 3)
    ),
    serotype = c(
      rep(c("Sero1", "Sero2"), times = 2, each = 2),
      rep(c("Sero1", "Sero2"), times = c(3, 6))
    ),
    dose = c(rep(c("VaxA0", "VaxA1"), 4), rep(c("VaxB1", "VaxB2", "VaxB3"), 3)),
    efficacy = c(0.45, 0.7, 0.6, 0.84, 0.5, 0.75, 0.5, 0.75, 0.6, 0.9, .95, 0.6, 0.9, .95, 0.6, 0.8, .9),
    from = c(rep(NA, 4), rep(2016, 4), rep(NA, 9)),
    to = c(rep(2015, 4), rep(NA, 13))
  )

  expect_error(
    compute_immunity(ri_data, efficacy, 'organised'),
    regexp = "\\bmust be empty\\b.*\\borganised\\b",
    class = 'pviem_unused_arg_error'
  )
  expect_error(
    compute_immunity(ri_data, efficacy, unused_arg = 'organised'),
    regexp = "\\bmust be empty\\b.*\\bunused_arg\\b",
    class = 'pviem_unused_arg_error'
  )

  expect_false(all(c(
    compute_immunity(ri_data, efficacy, dd_assumption = 'organised') |> anyNA(),
    compute_immunity(ri_data, efficacy, dd_assumption = 'random') |> anyNA()
  )))

  expect_snapshot(
    compute_immunity(ri_data, efficacy, dd_assumption = 'organised')[
      order(dist_code, year, vaccine, serotype),
    ] |>
      dplyr::tibble()
  )
  expect_snapshot(
    compute_immunity(ri_data, efficacy, dd_assumption = 'random')[
      order(dist_code, year, vaccine, serotype),
    ] |>
      dplyr::tibble()
  )

  expect_snapshot(
    compute_immunity_by_type(
      compute_immunity(ri_data, efficacy, dd_assumption = 'organised'),
      vax_imm_type = list('VaxA' = c("mucosal", "humoral"), 'VaxB' = "humoral")
    )[order(dist_code, year, serotype), ] |>
      dplyr::tibble()
  )
  expect_snapshot(
    compute_immunity_by_type(
      compute_immunity(ri_data, efficacy, dd_assumption = 'random'),
      vax_imm_type = list('VaxA' = c("mucosal", "humoral"), 'VaxB' = "humoral")
    )[order(dist_code, year, serotype), ] |>
      dplyr::tibble()
  )
  expect_snapshot(waldo::compare(
    compute_immunity(ri_data, efficacy, dd_assumption = 'organised')[,
      c('dist_code', 'year', 'serotype', 'immunity_level')
    ],
    compute_immunity_by_type(
      compute_immunity(ri_data, efficacy, dd_assumption = 'organised'),
      vax_imm_type = list('VaxA' = "mucosal", 'VaxB' = "humoral")
    )[, c('dist_code', 'year', 'serotype', 'immunity_level')]
  ))
})
