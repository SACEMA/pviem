test_that("doses shifting on vector works (shift_dose)", {
  doses <- (5:1) * 100
  n = length(doses)
  expect_equal(shift_dose(doses, rep(0, n)), doses)
  expect_equal(shift_dose(doses, rep(1, n)), c(doses[2:n], 0))
  expect_equal(shift_dose(doses, rep(.5, n)), (doses + c(doses[2:n], 0)) * .5)
  expect_equal(shift_dose(doses, rep(1, n)), shift_dose(doses, rep(1, n), "full")) # Make sure full is the default
  expect_equal(shift_dose(doses, rep(1, n), 'full'), shift_dose(doses, rep(1, n), "partial"))
  expect_equal(shift_dose(doses, rep(1.5, n), "partial"), shift_dose(doses, rep(1, n), "partial"))
})


test_that("dose shifting proportion computation works (compute_shift_prop)", {
  withr::local_seed(123)
  dcodes <- c("D1", "D2")

  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose = c("VaxA0", "VaxA1", "VaxB1", "VaxB2"),
    age = c(0, .5, .6, 1.5)
  )
  monthly_births <- tidyr::expand_grid(
    dist_code = dcodes,
    month = seq_len(12)
  ) %>%
    mutate(births = c(seq_len(12), 12.5 - seq_len(6), 6.1 + seq_len(6)))

#--- Uniform birth distribution
  expected <- dplyr::tibble( # vs_info expanded by dist_code and shift_prop = age (in year)
    dist_code = c("D1",  "D1",    "D1",    "D1",    "D2",    "D2",    "D2",    "D2"),
    vaccine  = c("VaxA", "VaxA",  "VaxB",  "VaxB",  "VaxA",  "VaxA",  "VaxB",  "VaxB"),
    dose    = c("VaxA0", "VaxA1", "VaxB1", "VaxB2", "VaxA0", "VaxA1", "VaxB1", "VaxB2"),
    shift_prop = c(0,     .5,      .6,      1.5,     0,       .5,      .6,      1.5)
  )

  expect_snapshot({
    waldo::compare(
      expected,
      compute_shift_prop(vs_info, dist_codes = dcodes)
    )
  })
#--- When monthly_births is provided
  expected <- expected %>%
    mutate(shift_prop = {
        birth_props <- monthly_births  %>%
          group_by(dist_code) %>%
          mutate(birth_prop = births / sum(births)) %>%
          ungroup()
        c(
          0, sum(birth_props$birth_prop[7:12]),
          sum(birth_props$birth_prop[6:12]) + birth_props$birth_prop[5] * 0.2,
          1 + sum(birth_props$birth_prop[7:12]),
          0, sum(birth_props$birth_prop[19:24]),
          sum(birth_props$birth_prop[18:24]) + birth_props$birth_prop[17] * 0.2,
          1 + sum(birth_props$birth_prop[19:24])
        )
    })

  expect_snapshot({
    waldo::compare(
      expected,
      compute_shift_prop(vs_info, monthly_births = monthly_births)
    )
  })
#--- Monthly births is prioritized over dist_codes
  expect_snapshot({
    waldo::compare(
      compute_shift_prop(vs_info, dist_codes = dcodes, monthly_births = monthly_births),
      compute_shift_prop(vs_info, monthly_births = monthly_births)
    )
  })
#--- Deprecated argument
  expect_warning(
    compute_shift_prop(vs_info, birth_distro = monthly_births %>% dplyr::rename(birth_prop = births)),
    "deprecated"
  )
  expect_error(compute_shift_prop(vs_info), class = "error_bad_arg")
})


test_that("doses shifting computation works (shift_doses)", {
  withr::local_seed(123)
  dcodes <- c("D1", "D2")

  shift_props <- dplyr::tibble( # vs_info expanded by dist_code and shift_prop = age (in year)
    dist_code = c("D1",  "D1",    "D1",    "D1",    "D2",    "D2",    "D2",    "D2"),
    vaccine  = c("VaxA", "VaxA",  "VaxB",  "VaxB",  "VaxA",  "VaxA",  "VaxB",  "VaxB"),
    dose    = c("VaxA0", "VaxA1", "VaxB1", "VaxB2", "VaxA0", "VaxA1", "VaxB1", "VaxB2"),
    shift_prop = c(0,     .5,      .6,      1.5,     0,       .4,      .6,      1.8)
  )
  doses <- tidyr::expand_grid(
    dist_code = dcodes,
    year = 2014:2017
  ) %>%
    mutate(
      VaxA0 = c(200, 220, 250, 270, 180, 200, 230, 250),
      VaxA1 = c(150, 160, 300, 180, 130, 140, 150, 260),
      VaxB1 = c(310, 320, 330, 340, 280, 290, 300, 310),
      VaxB2 = c(260, 370, 280, 250, 240, 350, 260, 270),
      live_births = c(400, 420, 450, 470, 380, 400, 430, 450)
    )

  #--- No Full shift
  shift_fn <- function(vax_doses, prop_idx) {
    i <- floor(shift_props$shift_prop[prop_idx])
    p <- rep(c(shift_props$shift_prop[prop_idx], shift_props$shift_prop[prop_idx+4]), each = 4) - i
    if (i > 0) vax_doses <- c(vax_doses[2:4], 0, vax_doses[6:8], 0)
    temp <- (1-p) * vax_doses
    temp[1:3] <- temp[1:3] + p[1] * vax_doses[2:4]
    temp[5:7] <- temp[5:7] + p[5] * vax_doses[6:8]
    temp
  }
  expected_full <- doses %>%
    mutate(
      VaxA1 = shift_fn(VaxA1, 2),
      VaxB1 = shift_fn(VaxB1, 3),
      VaxB2 = shift_fn(VaxB2, 4)
    )
  expect_snapshot({
    waldo::compare(
      expected_full,
      shift_doses(doses, shift_props),
      tolerance = 1e-6
    )
  })
#--- Partial shift
  expected_partial <- doses %>%
    mutate(VaxB2 = c(VaxB2[2:4], 0, VaxB2[6:8], 0))
  expect_snapshot({
    waldo::compare(
      expected_partial,
      shift_doses(doses, shift_props, shift_mode = "partial")
    )
  })
})
