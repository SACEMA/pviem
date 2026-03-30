# handle_extra_doses works

    Code
      waldo::compare(dplyr::arrange(dplyr::mutate(ri_data, VaxA0 = c(400, 200, 290,
        300, 210, 200), VaxB1 = c(400, 300, 350, 350, 250, 250)), dist_code, year),
      handle_extra_doses(ri_data = ri_data, neighbors = neighbors, max_level = 2,
        hed_assumption = "redistribute"))
    Output
      `class(old)`: "tbl_df"     "tbl" "data.frame"
      `class(new)`: "data.table"       "data.frame"

---

    Code
      waldo::compare(dplyr::arrange(dplyr::mutate(ri_data, VaxA0 = c(400, 200, 290,
        300, 210, 200), VaxB1 = c(400, 300, 350, 350, 200, 250)), dist_code, year),
      handle_extra_doses(ri_data = ri_data, neighbors = neighbors, max_level = 1,
        hed_assumption = "redistribute"))
    Output
      `class(old)`: "tbl_df"     "tbl" "data.frame"
      `class(new)`: "data.table"       "data.frame"

---

    Code
      waldo::compare(dplyr::mutate(ri_data, VaxA0 = c(400, 200, 250, 300, 150, 200),
      VaxB1 = c(300, 300, 350, 350, 200, 250)), handle_extra_doses(ri_data = ri_data,
        hed_assumption = "discard"))
    Output
      `class(old)`: "tbl_df"     "tbl" "data.frame"
      `class(new)`: "data.table"       "data.frame"

---

    Code
      waldo::compare(dplyr::mutate(ri_data, live_births = c(500, 450, 500, 400, 300,
        400)), handle_extra_doses(ri_data = ri_data, hed_assumption = "scale"))
    Output
      `class(old)`: "tbl_df"     "tbl" "data.frame"
      `class(new)`: "data.table"       "data.frame"

