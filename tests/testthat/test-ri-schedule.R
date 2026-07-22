test_that("vaccination schedule preprocessing works", {
  vs_info <- dplyr::tibble(
    vaccine = c("VaxA", "VaxA", "VaxB", "VaxB"),
    dose_num = c(0, 1, 1, 2),
    age = c(0, 6, 9, 1.5),
    age_unit = c("week", "week", "month", "year")
  )

  expect_snapshot({
    waldo::compare(
      vs_info |>
        dplyr::mutate(
          dose = paste0(vaccine, dose_num),
          age = age / c(52, 52, 12, 1)
        ) |>
        dplyr::select(vaccine, dose, age),
      preprocess_vs_info(vs_info)
    )
  })
  expect_snapshot({
    waldo::compare(
      preprocess_vs_info(vs_info),
      preprocess_vs_info(vs_info |> dplyr::mutate(age_unit = c("week", "Week", "MONth", "year")))
    )
  })
})
