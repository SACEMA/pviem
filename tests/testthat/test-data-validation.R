test_that("vaccination schedule validation works", {
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose_num = c(0, 1, 1, 2),
    age = c(0, 6, 9, 1.5),
    age_unit = c("week", "week", "month", "year")
  )

  expect_true(validate_vs_info(vs_info, preprocessed = FALSE))
  expect_true(validate_vs_info(preprocess_vs_info(vs_info), preprocessed = TRUE))
  expect_true(
    # Case insensitive
    validate_vs_info(vs_info |> dplyr::mutate(age_unit = c("week", "week", "month", "Year")))
  )

  expect_error(
    validate_vs_info(vs_info, FALSE),
    regexp = "\\bmust be empty\\b.*\\bFALSE\\b",
    class = 'pviem_unused_arg_error'
  )
  expect_error(
    validate_vs_info(names(vs_info), preprocessed = FALSE),
    regexp = "\\bclass|type\\b.*\\bdata.frame\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    validate_vs_info(data.frame(), preprocessed = FALSE),
    regexp = "\\bEmpty data\\b.*\\bvs_info\\b.*\\bmust not be empty\\b",
    class = 'pviem_empty_data_error'
  )
  expect_error(
    # Missing dose column which is not present in non-preprocessed data
    validate_vs_info(vs_info, preprocessed = TRUE),
    regexp = "\\bdose\\b.*\\bmissing\\b",
    class = 'pviem_bad_col_set_error'
  )
  expect_error(
    # dose_num should be integer
    validate_vs_info(vs_info |> dplyr::mutate(dose_num = as.character(dose_num))),
    regexp = "\\bBad column type\\b.*\\bdose_num\\b.*\\binteger\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    # NAs not allowed
    validate_vs_info(vs_info |> dplyr::mutate(dose_num = c(NA, 1, 1, 2))),
    regexp = "\\bBad column type\\b.*\\bdose_num\\b.*\\bmust not contain NA\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    # dose_num should be integer (No decimals allowed)
    validate_vs_info(vs_info |> dplyr::mutate(dose_num = c(0, 1.2, 1, 2))),
    regexp = "\\bBad column type\\b.*\\bdose_num\\b.*\\binteger\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    # dose number should be positive one digit
    validate_vs_info(
      preprocess_vs_info(vs_info) |> dplyr::mutate(dose = c('VaxA01', 'VaxA1', 'VaxB1', 'VaxB2')),
      preprocessed = TRUE
    ),
    regexp = "\\bBad column type\\b.*\\bpositive one digit\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    # dose should be present
    validate_vs_info(
      preprocess_vs_info(vs_info) |> dplyr::mutate(dose = c('VaxA', 'VaxA1', 'VaxB1', 'VaxB2')),
      preprocessed = TRUE
    ),
    regexp = "\\bBad column type\\b.*\\bpositive one digit\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    # age_unit should be one of "week", "month", "year" (not years) and no NA
    validate_vs_info(vs_info |> dplyr::mutate(age_unit = c(NA, "week", "month", "years"))),
    regexp = "\\bBad column type\\b.*\\bage_unit\\b.*\\bmust not contain NA\\b.*\\byear\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    # no whitespace in vaccine names
    validate_vs_info(vs_info |> dplyr::mutate(vaccine = c("Vax A", "VaxA", "VaxB", "VaxB"))),
    regexp = "\\bBad column type\\b.*\\bvaccine\\b.*\\bwhitespace\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    # age should be numeric
    validate_vs_info(vs_info |> dplyr::mutate(age = as.character(age))),
    regexp = "\\bBad column type\\b.*\\bage\\b.*\\bnumeric\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    validate_vs_info(vs_info |> dplyr::add_row(vs_info[1, ])),
    regexp = "\\bvs_info\\b.*\\bduplicated|duplicated\\b.*\\bvs_info\\b",
    class = 'pviem_duplicated_rows_error'
  )
  expect_error(
    # Must be unique by vaccine and dose_num
    validate_vs_info(vs_info |> dplyr::mutate(dose_num = c(0, 0, 1, 2))),
    regexp = "\\bvs_info\\b.*\\bduplicated|duplicated\\b.*\\bvs_info\\b",
    class = 'pviem_duplicated_rows_error'
  )
  expect_error(
    # Must be unique by dose
    validate_vs_info(
      preprocess_vs_info(vs_info) |>
        dplyr::mutate(dose = {
          dose[1] <- dose[2]
          dose
        }),
      preprocessed = TRUE
    ),
    regexp = "\\bvs_info\\b.*\\bduplicated|duplicated\\b.*\\bvs_info\\b",
    class = 'pviem_duplicated_rows_error'
  )

  # Consistency check -- This is also done for efficacy data
  expect_error(
    # Invalid first dose number (should be 0 or 1)
    validate_vs_info(vs_info |> dplyr::mutate(dose_num = c(0, 1, 2, 3))),
    regexp = "\\bInvalid vaccination schedule checks\\b.*\\bIFD\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    # Non-consecutive doses (should be 0, 1, 1, 2)
    validate_vs_info(vs_info |> dplyr::mutate(dose_num = c(0, 2, 1, 2))),
    regexp = "\\bInvalid vaccination schedule checks\\b.*\\bNCD\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    # Invalid first dose number (should be 0 or 1)
    validate_vs_info(
      preprocess_vs_info(vs_info) |>
        dplyr::mutate(dose = dplyr::if_else(dose == 'VaxA1', 'VaxA2', dose)),
      preprocessed = TRUE
    ),
    regexp = "\\bInvalid vaccination schedule checks\\b.*\\bNCD\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    # Unordered age values (Due to swapping the first 2 dose numbers)
    validate_vs_info(vs_info |> dplyr::mutate(dose_num = c(1, 0, 1, 2))),
    regexp = "\\bInvalid vaccination schedule checks\\b.*\\bUOA\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    # Unordered age values (Due to swapping the first 2 dose numbers)
    validate_vs_info(
      preprocess_vs_info(vs_info) |>
        dplyr::mutate(dose = {
          temp <- dose[1]
          dose[1] <- dose[2]
          dose[2] <- temp
          dose
        }),
      preprocessed = TRUE
    ),
    regexp = "\\bInvalid vaccination schedule checks\\b.*\\bUOA\\b",
    class = 'pviem_condition_fail_error'
  )
})

test_that("efficacy estimates validation works", {
  efficacy <- dplyr::tibble(
    serotype = rep(c("Sero1", "Sero2", "Sero12", "Sero2"), times = c(2, 1, 3, 2)),
    vaccine_type = rep(c("VaxA-type1", "VaxA-type2", "VaxB-type1", "VaxB-type2"), times = c(3, 1, 2, 2)),
    type = c("n-doses", "n doses", "per_dose", "per-dose", "n~doses", "ndoses", "Per dose", "perdose"),
    dose_num = c(0, 1, 0, 0, 1, 2, 1, 2),
    efficacy = c(0.45, 0.7, 0.6, 0.5, 0.6, 0.9, 0.6, 0.5),
    from = c(rep(NA, 3), 2016, rep(NA, 4)),
    to = c(rep(2015, 3), rep(NA, 5))
  )
  vs_info_raw <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose_num = c(0, 1, 1, 2),
    age = c(0, 6, 9, 1.5),
    age_unit = c("week", "week", "month", "year")
  )
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose = c('VaxA0', 'VaxA1', 'VaxB1', 'VaxB2'),
    age = c(0, .5, .2, 1.5),
  )

  expect_true(validate_efficacy(efficacy, vs_info, preprocessed = FALSE))
  expect_true(validate_efficacy(efficacy, vs_info_raw, preprocessed = FALSE))
  expect_true(validate_efficacy(preprocess_efficacy(efficacy, vs_info), vs_info, preprocessed = TRUE))

  expect_error(
    validate_efficacy(efficacy, vs_info, FALSE),
    regexp = "\\bmust be empty\\b.*\\bFALSE\\b",
    class = 'pviem_unused_arg_error'
  )
  expect_error(
    validate_efficacy(names(efficacy), vs_info, preprocessed = FALSE),
    regexp = "\\bclass|type\\b.*\\bdata.frame\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    validate_efficacy(data.frame(), vs_info, preprocessed = FALSE),
    regexp = "\\bEmpty data\\b.*\\befficacy\\b.*\\bmust not be empty\\b",
    class = 'pviem_empty_data_error'
  )
  expect_error(
    validate_efficacy(efficacy, vs_info, preprocessed = TRUE),
    regexp = "\\bdose\\b.*\\bmissing\\b",
    class = 'pviem_bad_col_set_error'
  )
  expect_error(
    validate_efficacy(efficacy |> dplyr::mutate(dose_num = as.character(dose_num)), vs_info),
    regexp = "\\bdose_num\\b.*\\binteger\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    # Invalid efficacy type (n-dose instead of n-doses)
    validate_efficacy(efficacy |> dplyr::mutate(type = dplyr::if_else(type == "n~doses", "n-dose", type)), vs_info),
    regexp = "\\bBad column type\\b.*\\btype\\b.*\\bn-doses\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    # Invalid efficacy value (greater than 1)
    validate_efficacy(efficacy |> dplyr::mutate(efficacy = c(1.45, .7, 0.6, 0.5, 0.6, 0.9, 0.6, 0.5)), vs_info),
    regexp = "\\bBad column type\\b.*\\befficacy\\b.*\\bbetween 0 and 1\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    # The vaccine name is incomplete (VaxA-type1 not Vax-type2)
    validate_efficacy(
      efficacy |>
        dplyr::mutate(vaccine_type = {
          vaccine_type[2] <- 'Vax-type1'
          vaccine_type
        }),
      vs_info
    ),
    regexp = "\\bBad column type\\b.*\\bvaccine_type\\b.*\\bVaxA\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    validate_efficacy(efficacy |> dplyr::add_row(efficacy[1, ]), vs_info),
    regexp = "\\befficacy\\b.*\\bduplicated|duplicated\\b.*\\befficacy\\b",
    class = 'pviem_duplicated_rows_error'
  )
  expect_error(
    # Must be unique by serotype, vaccine_type and dose_num
    # (for non-preprocessed) or dose (for preprocessed)
    validate_efficacy(efficacy |> dplyr::mutate(dose_num = c(0, 1, 0, 0, 1, 2, 1, 1)), vs_info),
    regexp = "\\befficacy\\b.*\\bduplicated|duplicated\\b.*\\befficacy\\b",
    class = 'pviem_duplicated_rows_error'
  )
  expect_error(
    validate_efficacy(
      preprocess_efficacy(efficacy, vs_info) |>
        dplyr::mutate(dose = {
          dose[2] <- 'VaxA0'
          dose
        }),
      vs_info,
      preprocessed = TRUE
    ),
    regexp = "\\befficacy\\b.*\\bduplicated|duplicated\\b.*\\befficacy\\b",
    class = 'pviem_duplicated_rows_error'
  )

  expect_error(
    # Unordered efficacy values (I swapped the first 2 dose numbers)
    validate_efficacy(efficacy |> dplyr::mutate(dose_num = c(1, 0, 0, 0, 1, 2, 1, 2)), vs_info),
    regexp = "\\bInvalid efficacy checks\\b.*\\bUOE\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    # Inconsistent efficacy type
    validate_efficacy(efficacy |> dplyr::mutate(type = dplyr::if_else(type == "n~doses", "per-dose", type)), vs_info),
    regexp = "\\bInvalid efficacy checks\\b.*\\bIET\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    # Inconsistent first dose number
    validate_efficacy(efficacy |> dplyr::mutate(dose_num = c(1, 2, 0, 0, 1, 2, 1, 2)), vs_info),
    regexp = "\\bInvalid efficacy checks\\b.*\\bIFD\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    # Non-consecutive dose numbers (for non-preprocessed (dose_num))
    validate_efficacy(efficacy |> dplyr::mutate(dose_num = c(0, 1, 0, 0, 1, 2, 1, 3)), vs_info),
    regexp = "\\bInvalid efficacy checks\\b.*\\bNCD\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    # Non-consecutive dose numbers (for preprocessed (dose))
    validate_efficacy(
      preprocess_efficacy(efficacy, vs_info) |>
        dplyr::mutate(dose = {
          dose[2] <- 'VaxA3'
          dose
        }),
      vs_info,
      preprocessed = TRUE
    ),
    regexp = "\\bInvalid efficacy checks\\b.*\\bNCD\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    # Inconsistent time range
    validate_efficacy(
      efficacy |>
        dplyr::mutate(from = {
          from[2] <- 2017
          from
        }),
      vs_info
    ),
    regexp = "\\bInvalid efficacy checks\\b.*\\bITR\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    # Invalid time range (to < from)
    validate_efficacy(
      efficacy |>
        dplyr::mutate(to = {
          to[4] <- 2014
          to
        }),
      vs_info
    ),
    regexp = "\\bInvalid efficacy checks\\b.*\\bNVR\\b",
    class = 'pviem_condition_fail_error'
  )
})

test_that("routine immunization data validation works", {
  ri_data <- tidyr::expand_grid(
    dist_code = c('D0', 'D1', 'D2'),
    year = 2015:2016
  ) |>
    dplyr::mutate(
      VaxA0 = c(400, 200, 250, 300, 150, 200),
      VaxA1 = c(150, 100, 300, 400, 200, 150),
      VaxB1 = c(300, 300, 350, 350, 200, 250),
      VaxB2 = c(250, 350, 200, 250, 250, 350),
      live_births = c(400, 450, 350, 400, 300, 400)
    )
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose = c('VaxA0', 'VaxA1', 'VaxB1', 'VaxB2'),
    age = c(0, .5, .2, 1.5)
  )
  expect_true(validate_ri_data(ri_data, vs_info))
  expect_true(validate_ri_data(
    ri_data |> dplyr::select(-live_births),
    vs_info
  ))

  expect_error(
    validate_ri_data(names(ri_data), vs_info),
    regexp = "\\bclass|type\\b.*\\bdata.frame\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    validate_ri_data(data.frame(), vs_info),
    regexp = "\\bEmpty data\\b.*\\bri_data\\b.*\\bmust not be empty\\b",
    class = 'pviem_empty_data_error'
  )
  expect_error(
    validate_ri_data(
      ri_data |>
        dplyr::rename_with(~ stringi::stri_replace_first_regex(., 'Vax', '')),
      vs_info
    ),
    regexp = "\\bAll dose columns\\b.*\\bvs_info\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    validate_ri_data(
      ri_data |>
        dplyr::rename_with(~ stringi::stri_replace_first_regex(., 'Vax', ''), dplyr::matches('VaxA')),
      vs_info
    ),
    regexp = "\\bAll dose columns\\b.*\\bvs_info\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    validate_ri_data(ri_data |> dplyr::rename(distcode = dist_code), vs_info),
    regexp = "\\bdist_code\\b.*\\bmissing\\b",
    class = 'pviem_bad_col_set_error'
  )
  expect_error(
    validate_ri_data(ri_data |> dplyr::mutate(year = as.character(year)), vs_info),
    regexp = "\\byear\\b.*\\bnumeric\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    validate_ri_data(ri_data |> dplyr::add_row(ri_data[1, ]), vs_info),
    regexp = "\\bri_data\\b.*\\bduplicated|duplicated\\b.*\\bri_data\\b",
    class = 'pviem_duplicated_rows_error'
  )
  #--- Should be unique by dist_code and year
  expect_error(
    validate_ri_data(ri_data |> dplyr::mutate(year = dplyr::if_else(dist_code == 'D1', 2015, year)), vs_info),
    regexp = "\\bri_data\\b.*\\bduplicated|duplicated\\b.*\\bri_data\\b",
    class = 'pviem_duplicated_rows_error'
  )
  expect_error(
    validate_ri_data(
      ri_data |>
        dplyr::mutate(year = dplyr::if_else(dist_code == 'D1' & year == 2015, 2014, year)),
      vs_info
    ),
    regexp = "[nN]on-consecutive\\b.*\\byear",
    class = 'pviem_non_consecutive_time_error'
  )
  expect_error(
    validate_ri_data(ri_data |> dplyr::rename(VaxA01 = VaxA0), vs_info),
    regexp = "\\bInvalid dose columns\\b.*\\bmust appear in the vaccination schedule\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    # Non consecutive dose column in ri_data
    validate_ri_data(
      ri_data |> dplyr::rename(VaxA2 = VaxA1),
      vs_info |> dplyr::add_row(vaccine = "VaxA", dose = 'VaxA2', age = .8)
    ),
    regexp = "\\bInvalid dose columns\\b.*\\bconsecutive dose numbers starting from the first dose\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    # Dose column for VaxA doesn't in ri_data doesn't start from the first dose (VaxA0)
    validate_ri_data(
      ri_data |> dplyr::rename(VaxA2 = VaxA0),
      vs_info |> dplyr::add_row(vaccine = "VaxA", dose = 'VaxA2', age = .8)
    ),
    regexp = "\\bInvalid dose columns\\b.*\\bconsecutive dose numbers starting from the first dose\\b",
    class = 'pviem_condition_fail_error'
  )
  #--- NEW: Live births can be provided as a column in ri_data
  # Everything above still holds when live_births is provided as a column in ri_data
  ri_data_lb <- ri_data |> dplyr::mutate(live_births = c(400, 450, 350, 400, 300, 400))
  expect_true(validate_ri_data(ri_data_lb, vs_info))
  expect_error(
    validate_ri_data(
      ri_data_lb |> dplyr::mutate(live_births = c(400, 450, NA, 400, 300, 400)),
      vs_info
    ),
    regexp = "\\bBad column type\\b.*\\blive_births\\b.*\\bmust not contain NA\\b",
    class = 'pviem_bad_col_type_error'
  )
})

test_that("live births data validation works", {
  withr::local_options(list(lifecycle_verbosity = "quiet"))

  live_births <- tidyr::expand_grid(dist_code = c('D0', 'D1', 'D2'), year = 2015:2016) |>
    dplyr::mutate(live_births = c(400, 450, 350, 400, 300, 400))

  expect_true(validate_live_births(live_births))

  expect_error(
    validate_live_births(names(live_births)),
    regexp = "\\bclass|type\\b.*\\bdata.frame\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    validate_live_births(data.frame()),
    regexp = "\\bEmpty data\\b.*\\blive_births\\b.*\\bmust not be empty\\b",
    class = 'pviem_empty_data_error'
  )
  expect_error(
    validate_live_births(live_births |> dplyr::rename(distcode = dist_code)),
    regexp = "\\bdist_code\\b.*\\bmissing\\b",
    class = 'pviem_bad_col_set_error'
  )
  expect_error(
    validate_live_births(live_births |> dplyr::mutate(year = as.character(year))),
    regexp = "\\byear\\b.*\\bnumeric\\b",
    class = 'pviem_bad_col_type_error'
  )
  expect_error(
    validate_live_births(live_births |> dplyr::add_row(live_births[1, ])),
    regexp = "\\blive_births\\b.*\\bduplicated|duplicated\\b.*\\blive_births\\b",
    class = 'pviem_duplicated_rows_error'
  )
  #-- Should be unique by dist_code and year
  expect_error(
    validate_live_births(live_births |> dplyr::mutate(year = dplyr::if_else(dist_code == 'D1', 2015, year))),
    regexp = "\\blive_births\\b.*\\bduplicated|duplicated\\b.*\\blive_births\\b",
    class = 'pviem_duplicated_rows_error'
  )
  expect_error(
    validate_live_births(
      live_births |> dplyr::mutate(year = dplyr::if_else(dist_code == 'D1' & year == 2015, 2014, year))
    ),
    regexp = "[nN]on-consecutive\\b.*\\byear",
    class = 'pviem_non_consecutive_time_error'
  )
})

test_that("birth seasonality data validation works", {
  birth_seasonality <- tidyr::expand_grid(
    dist_code = c('D0', 'D1', 'D2'),
    month = seq_len(12)
  ) |>
    dplyr::mutate(live_births = stats::runif(36))

  expect_true(validate_birth_seasonality(birth_seasonality))

  expect_error(
    validate_birth_seasonality(names(birth_seasonality)),
    regexp = "\\bclass|type\\b.*\\bdata.frame\\b",
    class = 'pviem_bad_arg_type_error'
  )
  expect_error(
    validate_birth_seasonality(data.frame()),
    regexp = "\\bEmpty data\\b.*\\bbirth_seasonality\\b.*\\bmust not be empty\\b",
    class = 'pviem_empty_data_error'
  )
  expect_error(
    validate_birth_seasonality(birth_seasonality |> dplyr::rename(distcode = dist_code)),
    regexp = "\\bdist_code\\b.*\\bmissing\\b",
    class = 'pviem_bad_col_set_error'
  )
  expect_error(
    validate_birth_seasonality(birth_seasonality |> dplyr::mutate(month = as.character(month))),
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
      birth_seasonality |>
        dplyr::mutate(month = dplyr::if_else(dist_code %in% c('D1', 'D2') & month == 2, 1, month))
    ),
    regexp = "\\bbirth_seasonality\\b.*\\bduplicated|duplicated\\b.*\\bbirth_seasonality\\b",
    class = 'pviem_duplicated_rows_error'
  )
  expect_error(
    validate_birth_seasonality(
      birth_seasonality |> dplyr::mutate(month = dplyr::if_else(dist_code == 'D1' & month == 1, 0, month))
    ),
    regexp = "between 1 and 12",
    class = 'pviem_out_of_range_error'
  )
  expect_error(
    validate_birth_seasonality(birth_seasonality[-1, ]),
    regexp = "\\bmonth\\b.*\\bduplicated\\b|\\bduplicated\\b.*\\bmonth\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    validate_birth_seasonality(
      birth_seasonality |> dplyr::filter(!(dist_code == 'D1' & month == 1))
    ),
    regexp = "\\bmonth\\b.*\\bduplicated\\b|\\bduplicated\\b.*\\bmonth\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    validate_birth_seasonality(
      birth_seasonality |> dplyr::filter(!(dist_code == 'D2' & month == 4))
    ),
    regexp = "\\bmonth\\b.*\\bduplicated\\b|\\bduplicated\\b.*\\bmonth\\b",
    class = 'pviem_condition_fail_error'
  )
})

test_that("sample pair validation works", {
  sample_pair <- get_default_sample_pair(dose_names = c("VaxA0", "VaxA1", "VaxB1", "VaxB2"))
  ri_data <- tidyr::expand_grid(dist_code = c('D0', 'D1', 'D2'), year = 2015:2016) |>
    dplyr::mutate(
      VaxA0 = c(400, 200, 250, 300, 150, 200),
      VaxA1 = c(150, 100, 300, 400, 200, 150),
      VaxB1 = c(300, 300, 350, 350, 200, 250),
      VaxB2 = c(250, 350, 200, 250, 250, 350),
      live_births = c(400, 450, 350, 400, 300, 400)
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

test_that("vaccine all data works", {
  withr::local_options(list(lifecycle_verbosity = "quiet"))

  sample_pair <- get_default_sample_pair(dose_names = c("VaxA0", "VaxA1", "VaxB1", "VaxB2"))
  vax_imm_type <- list('VaxA' = c("mucosal", "humoral"), 'VaxB' = "humoral")
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose = c('VaxA0', 'VaxA1', 'VaxB1', 'VaxB2'),
    age = c(0, .5, .2, 1.5),
  )
  efficacy <- data.table::data.table(
    serotype = c(rep(c("Sero1", "Sero2"), times = 3, each = 2), rep("Sero2", 2)),
    vaccine = rep(c("VaxA", "VaxB"), times = c(8, 6)),
    vaccine_type = rep(c("VaxA-type1", "VaxA-type2", "VaxB-type1", "VaxB-type2"), times = c(4, 4, 4, 2)),
    dose = c(rep(c("VaxA0", "VaxA1"), 4), rep(c("VaxB1", "VaxB2"), 3)),
    efficacy = c(0.45, 0.7, 0.6, 0.84, 0.5, 0.75, 0.5, 0.75, 0.6, 0.9, 0.6, 0.9, 0.6, 0.8),
    from = c(rep(NA, 4), rep(2016, 4), rep(NA, 6)),
    to = c(rep(2015, 4), rep(NA, 10))
  )[order(vaccine, vaccine_type, serotype, dose), ]
  ri_data <- tidyr::expand_grid(dist_code = c('D0', 'D1', 'D2'), year = 2015:2016) |>
    dplyr::mutate(
      VaxA0 = c(400, 200, 250, 300, 150, 200),
      VaxA1 = c(150, 100, 300, 400, 200, 150),
      VaxB1 = c(300, 300, 350, 350, 200, 250),
      VaxB2 = c(250, 350, 200, 250, 250, 350),
      live_births = c(400, 450, 350, 400, 300, 400)
    )
  live_births <- tidyr::expand_grid(dist_code = c('D0', 'D1', 'D2'), year = 2015:2016) |>
    dplyr::mutate(live_births = c(400, 450, 350, 400, 300, 400))
  birth_seasonality <- tidyr::expand_grid(
    dist_code = c('D0', 'D1', 'D2'),
    month = seq_len(12)
  ) |>
    dplyr::mutate(live_births = stats::runif(36))

  expect_true(validate_all_data(
    vs_info = vs_info,
    efficacy = efficacy,
    ri_data = ri_data
  ))
  expect_true(validate_all_data(
    vs_info = vs_info,
    efficacy = efficacy,
    ri_data = ri_data |> dplyr::select(-live_births),
    live_births = live_births
  ))
  expect_true(validate_all_data(
    vs_info = vs_info,
    efficacy = efficacy,
    ri_data = ri_data,
    live_births = live_births
  ))
  expect_true(validate_all_data(
    vs_info = vs_info,
    efficacy = efficacy,
    ri_data = ri_data,
    birth_seasonality = birth_seasonality
  ))
  expect_true(validate_all_data(
    vs_info = vs_info,
    efficacy = efficacy,
    ri_data = ri_data,
    live_births = live_births,
    birth_seasonality = birth_seasonality
  ))
  expect_true(validate_all_data(
    vs_info = vs_info,
    efficacy = efficacy,
    ri_data = ri_data,
    birth_seasonality = birth_seasonality,
    sample_pair = sample_pair,
    vax_imm_type = vax_imm_type
  ))
  expect_true(validate_all_data(
    vs_info = vs_info,
    efficacy = efficacy,
    ri_data = ri_data,
    sample_pair = sample_pair,
    vax_imm_type = vax_imm_type
  ))

  expect_error(
    validate_all_data(
      vs_info = vs_info,
      efficacy = efficacy,
      ri_data = ri_data,
      birth_seasonalities = birth_seasonality
    ),
    regexp = "\\bmust be empty\\b.*\\bbirth_seasonalities\\b",
    class = 'pviem_unused_arg_error'
  )

  expect_warning(
    validate_all_data(
      vs_info = vs_info,
      efficacy = efficacy,
      ri_data = ri_data |> dplyr::select(-live_births),
      live_births = live_births |> dplyr::mutate(dist_code = rep(c('D0', 'D3', 'D2'), each = 2)),
      birth_seasonality = birth_seasonality |>
        dplyr::mutate(dist_code = dplyr::if_else(dist_code == "D1", "D3", dist_code)),
      sample_pair = sample_pair,
      vax_imm_type = vax_imm_type
    ),
    regexp = "\\bpartial match\\b.*\\blive_births\\b.*\\bbirth_seasonality\\b",
    class = 'pviem_data_partial_match_warn'
  )
  expect_warning(
    validate_all_data(
      vs_info = vs_info,
      efficacy = efficacy,
      ri_data = ri_data,
      live_births = live_births |> dplyr::mutate(dist_code = rep(c('D0', 'D3', 'D2'), each = 2)),
      birth_seasonality = birth_seasonality |>
        dplyr::mutate(dist_code = dplyr::if_else(dist_code == "D1", "D3", dist_code)),
      sample_pair = sample_pair,
      vax_imm_type = vax_imm_type
    ),
    regexp = "\\bpartial match\\b.*\\bbirth_seasonality\\b",
    class = 'pviem_data_partial_match_warn'
  )
  expect_warning(
    validate_all_data(
      vs_info = vs_info,
      efficacy = efficacy,
      ri_data = ri_data,
      birth_seasonality = birth_seasonality |>
        dplyr::mutate(dist_code = dplyr::if_else(dist_code == "D1", "D3", dist_code)),
      sample_pair = sample_pair,
      vax_imm_type = vax_imm_type
    ),
    regexp = "\\bpartial match\\b.*\\bbirth_seasonality\\b",
    class = 'pviem_data_partial_match_warn'
  )

  expect_error(
    validate_all_data(
      vs_info = vs_info,
      efficacy = efficacy,
      ri_data = ri_data |> dplyr::select(-live_births),
      live_births = live_births |> dplyr::mutate(dist_code = stringi::stri_replace_first_regex(dist_code, "D", "")),
      birth_seasonality = birth_seasonality |> dplyr::mutate(dist_code = stringi::stri_c(dist_code, "1")),
      sample_pair = sample_pair,
      vax_imm_type = vax_imm_type
    ),
    regexp = "\\bComplete data mismatch\\b.*\\blive_births\\b.*\\bbirth_seasonality\\b",
    class = 'pviem_condition_fail_error'
  )
  expect_error(
    validate_all_data(
      vs_info = vs_info,
      efficacy = efficacy,
      ri_data = ri_data,
      birth_seasonality = birth_seasonality |> dplyr::mutate(dist_code = stringi::stri_c(dist_code, "1")),
      sample_pair = sample_pair,
      vax_imm_type = vax_imm_type
    ),
    regexp = "\\bComplete data mismatch\\b.*\\bbirth_seasonality\\b",
    class = 'pviem_condition_fail_error'
  )
})
