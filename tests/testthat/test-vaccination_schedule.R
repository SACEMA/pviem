test_that("vaccination schedule preprocessing works", {
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose_num = c(0, 1, 1, 2),
    age = c(0, 6, 9, 1.5),
    age_unit = c("week", "week", "month", "year")
  )

  expect_snapshot({
    waldo::compare(
      vs_info %>%
        mutate(
          dose = paste0(vaccine, dose_num),
          age = age / c(52, 52, 12, 1)
        ) %>%
        select(vaccine, dose, age),
      preprocess_vs(vs_info)
    )
  })
  expect_snapshot({
    waldo::compare(
      preprocess_vs(vs_info),
      preprocess_vs(vs_info %>% mutate(age_unit = c("week", "Week", "MONth", "year")))
    )
  })

  expect_error(preprocess_vs(vs_info %>% select(-age_unit)), class = "pviem_bad_col_set_error")
  expect_error(preprocess_vs(vs_info %>% mutate(age = as.character(age))), class = "pviem_bad_col_type_error")
  expect_error(
    preprocess_vs(vs_info %>% mutate(age_unit = c("week", "week", "months", "year"))),
    class = "pviem_bad_set_error"
  )
  expect_error(preprocess_vs(vs_info %>% dplyr::add_row(vs_info[1, ])), class = "pviem_duplicated_rows_error")
})
