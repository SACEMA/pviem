test_that("vaccination schedule preprocessing works", {
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose_num = c(0, 1, 1, 2),
    age = c(0, 6, 9, 1.5),
    age_unit = c("week", "week", "month", "year")
  )

  expect_snapshot({
    waldo::compare(
      vs_info %>% mutate(
        dose = paste0(vaccine, dose_num),
        age = age / c(52, 52, 12, 1)
      ) %>% select(vaccine, dose, age),
      preprocess_vs(vs_info)
    )
  })
  expect_snapshot({
    waldo::compare(
      preprocess_vs(vs_info),
      preprocess_vs(vs_info %>% mutate(age_unit = c("week", "Week", "MONth", "year")))
    )
  })

  expect_error(preprocess_vs(vs_info %>% select(-age_unit)), class = "error_missing_cols")
  expect_error(preprocess_vs(vs_info %>% mutate(age = as.character(age))), class = "error_bad_col_type")
  expect_error(preprocess_vs(vs_info %>% mutate(age_unit = c("week", "week", "months", "year"))), class = "error_bad_set")
  expect_error(preprocess_vs(
    vs_info %>% dplyr::add_row(vaccine = "VaxA", dose_num = 1, age = 6, age_unit = "week")),
    class = "error_duplicated_rows")
})
