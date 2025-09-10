test_that("Efficacy conversion from per-dose to n-doses works", {
  expect_equal(compute_ndoses_efficacy(0.5), 0.5)
  expect_equal(compute_ndoses_efficacy(0.5, 3), c(0.5, 0.75, 0.875))
  expect_equal(compute_ndoses_efficacy(c(0.4, 0.5)), c(0.4, 0.7))
  expect_equal(compute_ndoses_efficacy(c(0.4, 0.5), 2), c(0.4, 0.7))
  expect_error(compute_ndoses_efficacy(c(0.4, 0.5), 3), class= "error_bad_arg")
})

test_that("Efficacy preprocessing works", {
  efficacy <- data.frame(
    vaccine_type = c("VaxA-type1", "VaxA-type1", "VaxA-type1", "VaxA-type2", "VaxB-type1", "VaxB-type1"),
    serotype = c("Sero1", "Sero1", "Sero2", "Sero12", "Sero21", "Sero21"),
    type = c("n-doses", "n doses", "per_dose", "per-dose", "n doses", "ndoses"),
    dose_num = c(0, 1, 0, 0, 1, 2),
    efficacy = c(0.5, 0.8, 0.6, 0.5, 0.6, 0.9),
    from = c(NA, NA, NA, 2016, 2010, 2010),
    to = c(2015, 2015, 2015, NA, NA, NA)
  )
  vs_info <- data.frame(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose_num = c(0, 1, 1, 2),
    age = c(0, 6, 10, 18),
    age_unit = c("week", "month", "week", "month")
  )
  expect_snapshot(efficacy)
  expect_snapshot(vs_info)
  expect_snapshot(
    preprocess_efficacy(efficacy, vs_info) %>%
      dplyr::arrange(vaccine, vaccine_type, serotype, dose)
  )
})
