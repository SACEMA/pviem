test_that("redistribute_extra_doses_per_time works", {
  neighbors <- list(
    D0 = list(c('D1', 'D2', 'D3'), 'D4'),
    D1 = list('D0', c('D2', 'D3'), 'D4'),
    D2 = list(c('D0', 'D4'), c('D1', 'D3')),
    D3 = list(c('D0', 'D4'), c('D1', 'D2')),
    D4 = list(c('D2', 'D3'), 'D0', 'D1')
  )

  expect_equal(
    c(400, 300, 400, 350, 200),
    redistribute_extra_doses_per_time(
      admin_units = c('D0', 'D1', 'D2', 'D3', 'D4'),
      focus_time = 2015,
      focus_dose = list('VaxA0' = c(500, 275, 350, 400, 150)),
      birth_cohort = c(400, 300, 400, 350, 250),
      neighbors = neighbors,
      max_level = 1,
    )
  )
  expect_equal(
    c(400, 300, 400, 350, 225),
    redistribute_extra_doses_per_time(
      admin_units = c('D0', 'D1', 'D2', 'D3', 'D4'),
      focus_time = 2015,
      focus_dose = list('VaxA0' = c(500, 275, 350, 400, 150)),
      birth_cohort = c(400, 300, 400, 350, 250),
      neighbors = neighbors,
      max_level = 2,
    )
  )
  expect_equal(
    c(400, 300, 400, 350, 250),
    redistribute_extra_doses_per_time(
      admin_units = c('D0', 'D1', 'D2', 'D3', 'D4'),
      focus_time = 2015,
      focus_dose = list('VaxA0' = c(550, 275, 350, 400, 150)),
      birth_cohort = c(400, 300, 400, 350, 250),
      neighbors = neighbors,
      max_level = 2,
    )
  )
  expect_equal(
    redistribute_extra_doses_per_time(
      admin_units = c('D0', 'D1', 'D2', 'D3', 'D4'),
      focus_time = 2015,
      focus_dose = list('VaxA0' = c(500, 275, 350, 400, 150)),
      birth_cohort = c(400, 300, 400, 350, 250),
      neighbors = neighbors,
      max_level = 2,
    ),
    redistribute_extra_doses_per_time(
      admin_units = c('D0', 'D1', 'D2', 'D3', 'D4'),
      focus_time = 2015,
      focus_dose = list('VaxA0' = c(500, 275, 350, 400, 150)),
      birth_cohort = c(400, 300, 400, 350, 250),
      neighbors = neighbors,
      max_level = 3,
    )
  )

  expect_warning(
    redistribute_extra_doses_per_time(
      admin_units = c('D0', 'D1', 'D2', 'D3', 'D4'),
      focus_time = 2015,
      focus_dose = list('VaxA0' = c(550, 275, 350, 400, 150)),
      birth_cohort = c(400, 300, 400, 350, 250),
      neighbors = neighbors,
      max_level = 2,
      quiet = FALSE
    ),
    regexp = '25 VaxA0 doses',
    class = 'pviem_dose_lost_warn'
  )
  expect_warning(
    # 0 neighbor
    redistribute_extra_doses_per_time(
      admin_units = c('D0', 'D1', 'D2', 'D3', 'D4'),
      focus_time = 2015,
      focus_dose = list('VaxA0' = c(500, 300, 450, 400, 150)),
      birth_cohort = c(400, 300, 400, 350, 250),
      neighbors = neighbors,
      max_level = 1,
      quiet = FALSE
    ),
    regexp = '100 VaxA0 doses',
    class = 'pviem_dose_lost_warn'
  )
  expect_warning(
    # 0 receiver
    redistribute_extra_doses_per_time(
      admin_units = c('D0', 'D1', 'D2', 'D3', 'D4'),
      focus_time = 2015,
      focus_dose = list('VaxA0' = c(500, 300, 450, 400, 250)),
      birth_cohort = c(400, 300, 400, 350, 250),
      neighbors = neighbors,
      max_level = 1,
      quiet = FALSE
    ),
    regexp = '200 VaxA0 doses',
    class = 'pviem_dose_lost_warn'
  )
})

test_that("handle_extra_doses works", {
  withr::local_options(pviem.shuffle = FALSE)

  ri_data <- tidyr::expand_grid(dist_code = c("D0", "D1", "D2"), year = 2015:2016) |>
    dplyr::mutate(
      VaxA0 = c(500, 200, 250, 300, 150, 200),
      VaxA1 = c(150, 100, 300, 400, 200, 150),
      VaxB1 = c(300, 300, 500, 350, 200, 250),
      VaxB2 = c(250, 350, 200, 250, 250, 350),
      live_births = c(400, 450, 350, 400, 300, 400)
    )
  neighbors <- list(
    D0 = list(c('D1', 'D2')),
    D1 = list('D0', 'D2'),
    D2 = list('D0', 'D1')
  )

  expect_snapshot(waldo::compare(
    ri_data |>
      dplyr::mutate(
        VaxA0 = c(400, 200, 290, 300, 210, 200),
        VaxB1 = c(400, 300, 350, 350, 250, 250)
      ) |>
      dplyr::arrange(dist_code, year),
    handle_extra_doses(
      ri_data = ri_data,
      neighbors = neighbors,
      max_level = 2,
      hed_assumption = 'redistribute'
    )
  ))
  expect_snapshot(waldo::compare(
    ri_data |>
      dplyr::mutate(
        VaxA0 = c(400, 200, 290, 300, 210, 200),
        VaxB1 = c(400, 300, 350, 350, 200, 250)
      ) |>
      dplyr::arrange(dist_code, year),
    handle_extra_doses(
      ri_data = ri_data,
      neighbors = neighbors,
      max_level = 1,
      hed_assumption = 'redistribute'
    )
  ))

  expect_error(
    handle_extra_doses(ri_data, neighbors),
    regexp = "\\bmust be empty\\b.*\\bneighbors\\b",
    class = 'pviem_unused_arg_error'
  )
  expect_error(
    handle_extra_doses(ri_data, unused_arg = 'something'),
    regexp = "\\bmust be empty\\b.*\\bunused_arg\\b",
    class = 'pviem_unused_arg_error'
  )
  expect_warning(
    handle_extra_doses(
      ri_data = ri_data,
      neighbors = neighbors,
      max_level = 1,
      hed_assumption = 'redistribute',
      quiet = FALSE
    ),
    class = 'pviem_dose_lost_warn'
  )
  expect_error(
    handle_extra_doses(
      ri_data = ri_data,
      hed_assumption = 'redistribute'
    ),
    regexp = 'neighbors',
    class = 'pviem_bad_arg_type_error'
  )

  expect_snapshot(waldo::compare(
    ri_data |>
      dplyr::mutate(
        VaxA0 = c(400, 200, 250, 300, 150, 200),
        VaxB1 = c(300, 300, 350, 350, 200, 250)
      ),
    handle_extra_doses(
      ri_data = ri_data,
      hed_assumption = 'discard'
    )
  ))
  expect_snapshot(waldo::compare(
    ri_data |>
      dplyr::mutate(live_births = c(500, 450, 500, 400, 300, 400)),
    handle_extra_doses(
      ri_data = ri_data,
      hed_assumption = 'scale'
    )
  ))

  expect_error(
    handle_extra_doses(
      ri_data = ri_data,
      neighbors = neighbors,
      max_level = 1,
      hed_assumption = 'unknown',
      quiet = FALSE
    ),
    regexp = "should be one of\\b.*\\bredistribute"
  )
})
