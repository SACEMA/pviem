# vaccination schedule preprocessing works

    Code
      waldo::compare(vs_info %>% mutate(dose = paste0(vaccine, dose_num), age = age /
        c(52, 52, 12, 1)) %>% select(vaccine, dose, age), preprocess_vs_info(vs_info))
    Output
      v No differences

---

    Code
      waldo::compare(preprocess_vs_info(vs_info), preprocess_vs_info(vs_info %>%
        mutate(age_unit = c("week", "Week", "MONth", "year"))))
    Output
      v No differences

