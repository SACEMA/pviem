test_that("vaccination schedule validation works", {
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose_num = c(0, 1, 1, 2),
    age = c(0, 6, 9, 1.5),
    age_unit = c("week", "week", "month", "year")
  )

  expect_true(validate_vs_info(vs_info, preprocessed = FALSE))
  expect_true(validate_vs_info(preprocess_vs_info(vs_info), preprocessed = TRUE))

  expect_error(
    validate_vs_info(names(vs_info), preprocessed = FALSE),
    regexp = "\\bclass|type\\b.*\\bdata.frame\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    validate_vs_info(vs_info, preprocessed = TRUE),
    regexp = "\\bdose\\b.*\\bmissing\\b",
    class = 'pviem_bad_col_set_error'
  )
  expect_error(
    validate_vs_info(vs_info |> mutate(dose_num = as.character(dose_num))),
    regexp = "\\bdose_num\\b.*\\bnumeric\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    validate_vs_info(vs_info |> dplyr::add_row(vs_info[1, ])),
    regexp = "\\bvs_info\\b.*\\bduplicated|duplicated\\b.*\\bvs_info\\b",
    class = 'pviem_duplicated_rows_error'
  )
  expect_error(
    validate_vs_info(vs_info |> mutate(age_unit = c("week", "week", "month", "years"))),
    regexp = "\\binvalid\\b.*\\bbe in\\b",
    class = 'pviem_bad_set_error'
  )
  expect_true(
    # Case insensitive
    validate_vs_info(vs_info |> mutate(age_unit = c("week", "week", "month", "Year")))
  )
})

test_that("efficacy estimates validation works", {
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
    dose = c('VaxA0', 'VaxA1', 'VaxB1', 'VaxB2'),
    age = c(0, .5, .2, 1.5),
  )

  expect_true(validate_efficacy(efficacy, preprocessed = FALSE))
  expect_true(validate_efficacy(preprocess_efficacy(efficacy, vs_info), preprocessed = TRUE))

  expect_error(
    validate_efficacy(names(efficacy), preprocessed = FALSE),
    regexp = "\\bclass|type\\b.*\\bdata.frame\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    validate_efficacy(efficacy, preprocessed = TRUE),
    regexp = "\\bdose\\b.*\\bmissing\\b",
    class = 'pviem_bad_col_set_error'
  )
  expect_error(
    validate_efficacy(efficacy |> mutate(dose_num = as.character(dose_num))),
    regexp = "\\bdose_num\\b.*\\bnumeric\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    validate_efficacy(efficacy |> dplyr::add_row(efficacy[1, ])),
    regexp = "\\befficacy\\b.*\\bduplicated|duplicated\\b.*\\befficacy\\b",
    class = 'pviem_duplicated_rows_error'
  )
  expect_error(
    validate_efficacy(efficacy |> mutate(type = dplyr::if_else(type == "n~doses", "n-dose", type))),
    regexp = "\\binvalid\\b.*\\bn-doses\\b",
    class = 'pviem_mismatch_error'
  )
})

test_that("routine immunization data validation works", {
  ri_data <- tidyr::expand_grid(dist_code = c('D0', 'D1', 'D2'), year = 2015:2016) %>%
    mutate(
      VaxA0 = c(400, 200, 250, 300, 150, 200),
      VaxA1 = c(150, 100, 300, 400, 200, 150),
      VaxB1 = c(300, 300, 350, 350, 200, 250),
      VaxB2 = c(250, 350, 200, 250, 250, 350)
      # live_births = c(400, 450, 350, 400, 300, 400)
    )
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose = c('VaxA0', 'VaxA1', 'VaxB1', 'VaxB2'),
    age = c(0, .5, .2, 1.5),
  )
  expect_true(validate_ri_data(ri_data, vs_info))
  expect_true(validate_ri_data(ri_data |> mutate(live_births = c(400, 450, 350, 400, 300, 400)), vs_info))

  expect_error(
    validate_ri_data(names(ri_data), vs_info),
    regexp = "\\bclass|type\\b.*\\bdata.frame\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    validate_ri_data(ri_data |> dplyr::rename_with(~ stringr::str_remove(., 'Vax'), dplyr::matches('Vax')), vs_info),
    regexp = "\\bmatch at least one\\b.*\\bvs_info\\b",
    class = 'pviem_empty_set_error'
  )
  expect_error(
    validate_ri_data(ri_data |> dplyr::rename(distcode = dist_code), vs_info),
    regexp = "\\bdist_code\\b.*\\bmissing\\b",
    class = 'pviem_bad_col_set_error'
  )
  expect_error(
    validate_ri_data(ri_data |> mutate(year = as.character(year)), vs_info),
    regexp = "\\byear\\b.*\\bnumeric\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    validate_ri_data(ri_data |> dplyr::add_row(ri_data[1, ]), vs_info),
    regexp = "\\bri_data\\b.*\\bduplicated|duplicated\\b.*\\bri_data\\b",
    class = 'pviem_duplicated_rows_error'
  )
  expect_error(
    validate_ri_data(ri_data |> mutate(year = dplyr::if_else(dist_code == 'D1', 2015, year)), vs_info),
    regexp = "\\byear\\b.*\\bconsecutive\\b",
    class = 'pviem_non_consecutive_years_error'
  )
})

test_that("live births data validation works", {
  live_births <- tidyr::expand_grid(dist_code = c('D0', 'D1', 'D2'), year = 2015:2016) %>%
    mutate(live_births = c(400, 450, 350, 400, 300, 400))

  expect_true(validate_live_births(live_births))

  expect_error(
    validate_live_births(names(live_births)),
    regexp = "\\bclass|type\\b.*\\bdata.frame\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    validate_live_births(live_births |> dplyr::rename(distcode = dist_code)),
    regexp = "\\bdist_code\\b.*\\bmissing\\b",
    class = 'pviem_bad_col_set_error'
  )
  expect_error(
    validate_live_births(live_births |> mutate(year = as.character(year))),
    regexp = "\\byear\\b.*\\bnumeric\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    validate_live_births(live_births |> dplyr::add_row(live_births[1, ])),
    regexp = "\\blive_births\\b.*\\bduplicated|duplicated\\b.*\\blive_births\\b",
    class = 'pviem_duplicated_rows_error'
  )
  expect_error(
    validate_live_births(live_births |> mutate(year = dplyr::if_else(dist_code == 'D1', 2015, year))),
    regexp = "\\byear\\b.*\\bconsecutive\\b",
    class = 'pviem_non_consecutive_years_error'
  )
})

test_that("birth seasonality data validation works", {
  birth_seasonality <- tidyr::expand_grid(
    dist_code = c('D0', 'D1', 'D2'),
    month = seq_len(12)
  ) %>%
    mutate(births = stats::runif(36))

  expect_true(validate_birth_seasonality(birth_seasonality))

  expect_error(
    validate_birth_seasonality(names(birth_seasonality)),
    regexp = "\\bclass|type\\b.*\\bdata.frame\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    validate_birth_seasonality(birth_seasonality |> dplyr::rename(distcode = dist_code)),
    regexp = "\\bdist_code\\b.*\\bmissing\\b",
    class = 'pviem_bad_col_set_error'
  )
  expect_error(
    validate_birth_seasonality(birth_seasonality |> mutate(month = as.character(month))),
    regexp = "\\bmonth\\b.*\\bnumeric\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    validate_birth_seasonality(birth_seasonality |> dplyr::add_row(birth_seasonality[1, ])),
    regexp = "\\bbirth_seasonality\\b.*\\bduplicated|duplicated\\b.*\\bbirth_seasonality\\b",
    class = 'pviem_duplicated_rows_error'
  )
  expect_error(
    validate_birth_seasonality(
      birth_seasonality |> mutate(month = dplyr::if_else(dist_code == 'D1' & month == 1, 0, month))
    ),
    regexp = "between 1 and 12",
    class = 'pviem_out_of_range_error'
  )
  expect_error(
    validate_birth_seasonality(
      birth_seasonality |> mutate(month = dplyr::if_else(dist_code %in% c('D1', 'D2') & month == 2, 1, month))
    ),
    regexp = "\\bmonth\\b.*\\bduplicated|duplicated\\b.*\\bmonth\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    validate_birth_seasonality(birth_seasonality[-1, ]),
    regexp = "\\bmonth\\b.*\\bduplicated|duplicated\\b.*\\bmonth\\b",
    class = 'pviem_condition_fail_error'
  )
})

test_that("sample pair validation works", {
  sample_pair <- get_default_sample_pair(dose_names = c("VaxA0", "VaxA1", "VaxB1", "VaxB2"))
  ri_data <- tidyr::expand_grid(dist_code = c('D0', 'D1', 'D2'), year = 2015:2016) %>%
    mutate(
      VaxA0 = c(400, 200, 250, 300, 150, 200),
      VaxA1 = c(150, 100, 300, 400, 200, 150),
      VaxB1 = c(300, 300, 350, 350, 200, 250),
      VaxB2 = c(250, 350, 200, 250, 250, 350)
      # live_births = c(400, 450, 350, 400, 300, 400)
    )

  expect_true(validate_sample_pair(sample_pair, ri_data))

  expect_error(
    validate_sample_pair(names(sample_pair), ri_data),
    regexp = "\\bclass|type\\b.*\\blist\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    validate_sample_pair(c(sample_pair, VaxA0 = 'VaxA1'), ri_data),
    regexp = "\\bnamed list\\b.*\\bunique\\b",
    class = 'pviem_bad_named_list_error'
  )
  expect_error(
    validate_sample_pair(c(sample_pair, unknown = 'IPV'), ri_data),
    regexp = "\\bname/value pairs\\b.*\\bdose names in ri_data\\b",
    class = 'pviem_condition_fail_error'
  )
})

test_that("vaccine immunity type validation works", {
  vax_imm_type <- list('VaxA' = c("mucosal", "humoral"), 'VaxB' = "humoral")
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose = c('VaxA0', 'VaxA1', 'VaxB1', 'VaxB2'),
    age = c(0, .5, .2, 1.5),
  )

  expect_true(validate_vax_imm_type(vax_imm_type, vs_info))

  expect_error(
    validate_vax_imm_type(names(vax_imm_type), vs_info),
    regexp = "\\bclass|type\\b.*\\blist\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    validate_vax_imm_type(c(vax_imm_type, VaxA = 'VaxA1'), vs_info),
    regexp = "\\bnamed list\\b.*\\bunique\\b",
    class = 'pviem_bad_named_list_error'
  )
  expect_error(
    validate_vax_imm_type(c(vax_imm_type, VaxC = 'mucosal'), vs_info),
    regexp = "\\bnames\\b.*\\bvaccine names in vs_info\\b",
    class = 'pviem_condition_fail_error'
  )
})
