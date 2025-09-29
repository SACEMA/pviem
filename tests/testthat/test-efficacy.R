test_that("Efficacy conversion from per-dose to n-doses works", {
  expect_equal(compute_ndoses_efficacy(0.5), 0.5)
  expect_equal(compute_ndoses_efficacy(0.5, 3), c(0.5, 0.75, 0.875))
  expect_equal(compute_ndoses_efficacy(c(0.6, 0.5)), c(0.6, 0.8))
  expect_equal(compute_ndoses_efficacy(c(0.6, 0.5), 2), c(0.6, 0.8))
  expect_error(compute_ndoses_efficacy(c(0.4, 0.5), 3), class = "pviem_bad_arg_error")
})

test_that("Efficacy preprocessing works", {
  efficacy <- dplyr::tibble(
    vaccine_type = rep(c("VaxA-type1", "VaxA-type2", "VaxB-type1", "VaxB-type2"), times = c(3, 1, 2, 2)),
    serotype = rep(c("Sero1", "Sero2", "Sero12", "Sero2"), times = c(2, 1, 3, 2)),
    type = c("n-doses", "n doses", "per_dose", "per-dose", "n~doses", "ndoses", "Per dose", "perdose"),
    dose_num = c(0, 1, 0, 0, 1, 2, 1, 2),
    efficacy = c(0.45, 0.7, 0.6, 0.5, 0.6, 0.9, 0.6, 0.5),
    from = c(rep(NA, 3), 2016, rep(NA, 4)),
    to = c(rep(2015, 3), rep(NA, 5))
  )
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose_num = c(0, 1, 1, 2),
    age = c(0, 6, 10, 18),
    age_unit = c("week", "month", "week", "month")
  ) %>%
    preprocess_vs()

  expected <- dplyr::tibble(
    vaccine = rep(c("VaxA", "VaxB"), times = c(8, 6)),
    vaccine_type = rep(c("VaxA-type1", "VaxA-type2", "VaxB-type1", "VaxB-type2"), times = c(4, 4, 4, 2)),
    serotype = c(rep(c("Sero1", "Sero2"), times = 3, each = 2), rep("Sero2", 2)),
    dose = c(rep(c("VaxA0", "VaxA1"), 4), rep(c("VaxB1", "VaxB2"), 3)),
    efficacy = c(0.45, 0.7, 0.6, 0.84, 0.5, 0.75, 0.5, 0.75, 0.6, 0.9, 0.6, 0.9, 0.6, 0.8),
    from = c(rep(NA, 4), rep(2016, 4), rep(NA, 6)),
    to = c(rep(2015, 4), rep(NA, 10))
  ) %>%
    dplyr::arrange(vaccine, vaccine_type, serotype, dose)
  expect_snapshot(waldo::compare(
    expected,
    preprocess_efficacy(efficacy, vs_info)
  ))

  expect_error(preprocess_efficacy(efficacy %>% dplyr::select(-dose_num), vs_info), class = "pviem_bad_col_set_error")
  expect_error(
    preprocess_efficacy(efficacy %>% dplyr::mutate(efficacy = as.character(efficacy)), vs_info),
    class = "pviem_bad_col_type_error"
  )
  expect_error(
    preprocess_efficacy(efficacy %>% dplyr::add_row(efficacy[1, ]), vs_info),
    class = "pviem_duplicated_rows_error"
  )
  expect_error(
    preprocess_efficacy(
      efficacy %>%
        dplyr::mutate(
          type = c("m-doses", "n doses", "per_dose", "per-dose", "n~doses", "ndoses", "per dose", "perdose") # invalid type in the first row ("m-doses")
        ),
      vs_info
    ),
    class = "pviem_mismatch_error"
  )
})
