# handle_extra_doses works

    Code
      waldo::compare(ri_data %>% mutate(VaxA0 = c(400, 200, 290, 300, 210, 200),
      VaxB1 = c(400, 300, 350, 350, 250, 250)) %>% dplyr::arrange(year),
      handle_extra_doses(ri_data = ri_data, neighbors = neighbors, max_level = 2,
        hed_assumption = "redistribute"))
    Output
      `names(old)[1:5]`: "dist_code" "year"      "VaxA0" "VaxA1" "VaxB1"
      `names(new)[1:5]`: "year"      "dist_code" "VaxA0" "VaxA1" "VaxB1"

---

    Code
      waldo::compare(ri_data %>% mutate(VaxA0 = c(400, 200, 290, 300, 210, 200),
      VaxB1 = c(400, 300, 350, 350, 200, 250)) %>% dplyr::arrange(year),
      handle_extra_doses(ri_data = ri_data, neighbors = neighbors, max_level = 1,
        hed_assumption = "redistribute"))
    Output
      `names(old)[1:5]`: "dist_code" "year"      "VaxA0" "VaxA1" "VaxB1"
      `names(new)[1:5]`: "year"      "dist_code" "VaxA0" "VaxA1" "VaxB1"

---

    Code
      waldo::compare(ri_data %>% mutate(VaxA0 = c(400, 200, 250, 300, 150, 200),
      VaxB1 = c(300, 300, 350, 350, 200, 250)), handle_extra_doses(ri_data = ri_data,
        hed_assumption = "discard"))
    Output
      v No differences

---

    Code
      waldo::compare(ri_data %>% mutate(live_births = c(500, 450, 500, 400, 300, 400)),
      handle_extra_doses(ri_data = ri_data, hed_assumption = "scale"))
    Output
      v No differences

