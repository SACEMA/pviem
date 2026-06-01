test_that("doses shifting on vector works (shift_dose)", {
  doses <- (5:1) * 100
  n = length(doses)
  expect_equal(shift_dose(doses, rep(0, n)), doses)
  expect_equal(shift_dose(doses, rep(1, n)), c(doses[2:n], 0))
  expect_equal(shift_dose(doses, rep(.25, n)), doses * .75 + c(doses[-1], 0) * .25)
  expect_equal(shift_dose(doses, rep(1, n)), shift_dose(doses, rep(1, n), shift_mode = "full")) # Make sure full is the default
  expect_equal(shift_dose(doses, rep(1, n), shift_mode = "full"), shift_dose(doses, rep(1, n), shift_mode = "partial"))
  expect_equal(
    shift_dose(doses, rep(1.5, n), shift_mode = "partial"),
    shift_dose(doses, rep(1, n), shift_mode = "partial")
  )
  expect_equal(shift_dose(doses, .5), shift_dose(doses, rep(.5, n)))
  # --- Warning when shift_prop is too large
  expect_warning(
    shift_dose(doses, 10.5),
    regexp = "\\b[Ii]nsufficient time points\\b",
    class = "pviem_shift_prop_too_large"
  )
  expect_warning(
    shift_dose(doses, 10.5, dose = "VaxA0", admin = c("D1", "D2")), # More informative
    regexp = "\\b[Ii]nsufficient time points\\b.*\\bVaxA0\\b.*\\bD1->D2\\b",
    class = "pviem_shift_prop_too_large"
  )
})


test_that("dose shifting proportion computation works (compute_shift_prop)", {
  withr::local_seed(123)
  dcodes <- c("D1", "D2")

  doses <- tidyr::expand_grid(
    dist_code = dcodes,
    year = 2014:2017
  ) |>
    dplyr::mutate(
      VaxA0 = c(200, 220, 250, 270, 180, 200, 230, 250),
      VaxA1 = c(150, 160, 300, 180, 130, 140, 150, 260),
      VaxB1 = c(310, 320, 330, 340, 280, 290, 300, 310),
      VaxB2 = c(260, 370, 280, 250, 240, 350, 260, 270),
      live_births = c(400, 420, 450, 470, 380, 400, 430, 450)
    )
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose = c("VaxA0", "VaxA1", "VaxB1", "VaxB2"),
    age = c(0, .5, .6, 1.5)
  )
  birth_seasonality <- tidyr::expand_grid(
    dist_code = dcodes,
    month = seq_len(12)
  ) |>
    dplyr::mutate(live_births = c(1:12, 12.5 - seq_len(6), 6.1 + seq_len(6)))

  #--- Uniform birth distribution
  expected <- dplyr::tibble(
    # vs_info expanded by dist_code and prop = age (in year)
    dist_code = c("D1", "D1", "D1", "D1", "D2", "D2", "D2", "D2"),
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB", "VaxA", "VaxA", "VaxB", "VaxB"),
    dose = c("VaxA0", "VaxA1", "VaxB1", "VaxB2", "VaxA0", "VaxA1", "VaxB1", "VaxB2"),
    prop = c(0, .5, .6, 1.5, 0, .5, .6, 1.5)
  )

  expect_error(
    compute_shift_prop(vs_info, unused_arg = "unused"),
    regexp = "\\bmust be empty\\b.*\\bunused_arg\\b",
    class = 'pviem_unused_arg_error'
  )

  expect_snapshot({
    waldo::compare(
      expected,
      # compute_shift_prop(vs_info, dist_codes = dcodes)
      compute_shift_prop(vs_info, admin_info = doses)
    )
  })
  #--- When birth_seasonality is provided
  expected <- expected |>
    dplyr::mutate(prop = {
      birth_props <- birth_seasonality |>
        dplyr::group_by(dist_code) |>
        dplyr::mutate(birth_prop = live_births / sum(live_births)) |>
        dplyr::ungroup()
      c(
        0,
        sum(birth_props$birth_prop[7:12]),
        sum(birth_props$birth_prop[6:12]) + birth_props$birth_prop[5] * 0.2,
        1 + sum(birth_props$birth_prop[7:12]),
        0,
        sum(birth_props$birth_prop[19:24]),
        sum(birth_props$birth_prop[18:24]) + birth_props$birth_prop[17] * 0.2,
        1 + sum(birth_props$birth_prop[19:24])
      )
    })

  expect_snapshot({
    waldo::compare(
      expected,
      compute_shift_prop(vs_info, birth_seasonality = birth_seasonality),
      tolerance = 1e-6
    )
  })
  #--- birth_seasonality is prioritized over dist_codes
  expect_snapshot({
    waldo::compare(
      compute_shift_prop(vs_info, dist_codes = dcodes, birth_seasonality = birth_seasonality),
      compute_shift_prop(vs_info, birth_seasonality = birth_seasonality)
    )
  })
  #--- Error when neither admin_info nor birth_seasonality is provided for yearly data
  expect_error(
    compute_shift_prop(vs_info),
    regexp = "\\bbirth_seasonality\\b.*\\badmin_info|admin_info\\b.*\\bbirth_seasonality\\b",
    class = "pviem_bad_arg_error"
  )
  #--- Fine when neither admin_info nor birth_seasonality is provided for monthly data
  expect_silent(
    with_config(list(monthly = TRUE), compute_shift_prop(vs_info))
  )
  #--- Warning when dist_codes is provided without birth_seasonality
  expect_warning(
    compute_shift_prop(vs_info, dist_codes = dcodes),
    regexp = "\\bdist_codes\\b.*\\bdeprecated\\b"
  )
  #--- Error when admin length in `config_pviem()` > 1 when using dist_codes
  expect_error(
    expect_warning(
      with_config(
        list(admin = c("province", "district")),
        compute_shift_prop(vs_info, dist_codes = dcodes)
      ),
      regexp = "\\bdist_codes\\b.*\\bdeprecated\\b"
    ),
    regexp = "\\badmin\\b.*\\bmust have only one column name\\b",
    class = "pviem_bad_arg_error"
  )
  #--- Fine when either admin_info or birth_seasonality is provided
  expect_silent(
    compute_shift_prop(vs_info, dist_codes = dcodes, admin_info = doses)
  )
  expect_silent(
    compute_shift_prop(vs_info, dist_codes = dcodes, birth_seasonality = birth_seasonality)
  )
  #--- Different results when month column is set in config_pviem
  expect_snapshot(
    waldo::compare(
      compute_shift_prop(vs_info, admin_info = doses) |> colnames(),
      with_config(list(monthly = TRUE), compute_shift_prop(vs_info, admin_info = doses) |> colnames())
    )
  )

  #--- When fraction of years to shift is less than a month to fix #14
  expect_snapshot({
    waldo::compare(
      expected |>
        dplyr::filter(dist_code == "D1") |>
        dplyr::mutate(
          prop = dplyr::if_else(
            dose == "VaxB2",
            1 + birth_seasonality$live_births[12] / sum(birth_seasonality$live_births[1:12]) * 0.05 * 12,
            prop
          )
        ),
      compute_shift_prop(
        vs_info |> dplyr::mutate(age = dplyr::if_else(dose == "VaxB2", 1.05, age)),
        birth_seasonality = birth_seasonality |> dplyr::filter(dist_code == "D1")
      ),
      tolerance = 1e-6
    )
  })
})


test_that("doses shifting computation works (shift_doses)", {
  withr::local_seed(123)
  dcodes <- c("D1", "D2")

  doses <- tidyr::expand_grid(
    dist_code = dcodes,
    year = 2014:2017
  ) |>
    dplyr::mutate(
      VaxA0 = c(200, 220, 250, 270, 180, 200, 230, 250),
      VaxA1 = c(150, 160, 300, 180, 130, 140, 150, 260),
      VaxB1 = c(310, 320, 330, 340, 280, 290, 300, 310),
      VaxB2 = c(260, 370, 280, 250, 240, 350, 260, 270),
      live_births = c(400, 420, 450, 470, 380, 400, 430, 450)
    )
  shift_props <- data.frame(
    # vs_info expanded by dist_code and prop = age (in year)
    dist_code = c("D1", "D1", "D1", "D1", "D2", "D2", "D2", "D2"),
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB", "VaxA", "VaxA", "VaxB", "VaxB"),
    dose = c("VaxA0", "VaxA1", "VaxB1", "VaxB2", "VaxA0", "VaxA1", "VaxB1", "VaxB2"),
    prop = c(0, 0.5, 0.6, 1.5, 0, 0.4, 0.6, 1.8)
  )

  #--- No Full shift
  shift_fn <- function(vax_doses, prop_idx) {
    i <- floor(shift_props$prop[prop_idx])
    p <- rep(c(shift_props$prop[prop_idx], shift_props$prop[prop_idx + 4]), each = 4) - i
    if (i > 0) {
      vax_doses <- c(vax_doses[2:4], 0, vax_doses[6:8], 0)
    }
    temp <- (1 - p) * vax_doses
    temp[1:3] <- temp[1:3] + p[1] * vax_doses[2:4]
    temp[5:7] <- temp[5:7] + p[5] * vax_doses[6:8]
    temp
  }
  expected_full <- doses |>
    dplyr::mutate(
      VaxA1 = shift_fn(VaxA1, 2),
      VaxB1 = shift_fn(VaxB1, 3),
      VaxB2 = shift_fn(VaxB2, 4)
    )

  #--- Error when unused arguments are provided
  expect_error(
    shift_doses(doses, shift_props),
    regexp = "\\bmust be empty\\b.*\\bshift_props\\b",
    class = 'pviem_unused_arg_error'
  )
  expect_error(
    compute_shift_prop(vs_info, unused_arg = "unused"),
    regexp = "\\bmust be empty\\b.*\\bunused_arg\\b",
    class = 'pviem_unused_arg_error'
  )
  #--- Error when shift_mode is invalid
  expect_error(
    shift_doses(doses, shift_mode = "invalid"),
    regexp = "^(?=.*\\bshift_mode\\b)(?=.*\\bone of\\b)(?=.*\\bfull\\b)(?=.*\\bnot\\b)(?=.*\\binvalid\\b).+$",
    perl = TRUE
  )
  #--- Full shift
  expect_snapshot({
    waldo::compare(
      expected_full,
      shift_doses(doses, shift_prop = shift_props),
      tolerance = 1e-6
    )
  })
  #--- Partial shift
  expected_partial <- doses |>
    dplyr::mutate(VaxB2 = c(VaxB2[2:4], 0, VaxB2[6:8], 0))
  expect_snapshot({
    waldo::compare(
      expected_partial,
      shift_doses(doses, shift_prop = shift_props, shift_mode = "partial")
    )
  })
  #--- Shift when shift_prop isn't provided
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose = c("VaxA0", "VaxA1", "VaxB1", "VaxB2"),
    age = c(0, .5, .6, 1.5)
  )
  birth_seasonality <- tidyr::expand_grid(
    dist_code = dcodes,
    month = seq_len(12)
  ) |>
    dplyr::mutate(live_births = c(1:12, 12.5 - seq_len(6), 6.1 + seq_len(6)))

  #--- Error when neither shift_prop nor vs_info is provided
  expect_error(
    shift_doses(doses),
    regexp = "\\bvs_info\\b.*\\must be provided\\b.*\\bshift_prop\\b.*\\is not\\b",
    class = "pviem_bad_arg_error"
  )
  expect_error(
    shift_doses(doses, birth_seasonality = birth_seasonality),
    regexp = "\\bvs_info\\b.*\\must be provided\\b.*\\bshift_prop\\b.*\\is not\\b",
    class = "pviem_bad_arg_error"
  )
  #--- Fine when vs_info is provided when shift_prop is not
  expect_no_error(
    shift_doses(doses, vs_info = vs_info)
  )
  #--- Warning when age at dose is greater than the time range
  expect_warning(
    shift_doses(doses |> dplyr::filter(year == 2015, dist_code == "D1"), vs_info = vs_info),
    regexp = "\\b[Ii]nsufficient time points\\b.*\\bVaxB2\\b",
    class = "pviem_shift_prop_too_large",
    perl = TRUE
  )
  #--- Shift proportions is computed internally when shift_prop is not provided
  expect_snapshot({
    waldo::compare(
      shift_doses(doses, shift_prop = compute_shift_prop(vs_info, birth_seasonality = birth_seasonality)),
      shift_doses(doses, vs_info = vs_info, birth_seasonality = birth_seasonality),
      tolerance = 1e-6
    )
  })
})
