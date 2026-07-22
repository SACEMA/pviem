# vaccination schedule preprocessing works

    Code
      waldo::compare(dplyr::select(dplyr::mutate(vs_info, dose = paste0(vaccine,
        dose_num), age = age / c(52, 52, 12, 1)), vaccine, dose, age),
      preprocess_vs_info(vs_info))
    Output
      `class(old)`: "tbl_df"     "tbl" "data.frame"
      `class(new)`: "data.table"       "data.frame"

---

    Code
      waldo::compare(preprocess_vs_info(vs_info), preprocess_vs_info(dplyr::mutate(
        vs_info, age_unit = c("week", "Week", "MONth", "year"))))
    Output
      v No differences

