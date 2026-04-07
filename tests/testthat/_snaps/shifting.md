# dose shifting proportion computation works (compute_shift_prop)

    Code
      waldo::compare(expected, compute_shift_prop(vs_info, admin_info = doses))
    Output
      `class(old)`: "tbl_df"     "tbl" "data.frame"
      `class(new)`: "data.table"       "data.frame"

---

    Code
      waldo::compare(expected, compute_shift_prop(vs_info, birth_seasonality = birth_seasonality),
      tolerance = 1e-06)
    Output
      `class(old)`: "tbl_df"     "tbl" "data.frame"
      `class(new)`: "data.table"       "data.frame"

---

    Code
      waldo::compare(compute_shift_prop(vs_info, dist_codes = dcodes,
        birth_seasonality = birth_seasonality), compute_shift_prop(vs_info,
        birth_seasonality = birth_seasonality))
    Output
      v No differences

---

    Code
      waldo::compare(colnames(compute_shift_prop(vs_info, admin_info = doses)), {
        config_pviem(monthly = TRUE)
        colnames(compute_shift_prop(vs_info, admin_info = doses))
      })
    Output
      `old`: "dist_code" "vaccine" "dose" "prop"
      `new`: "month"     "vaccine" "dose" "prop"

---

    Code
      waldo::compare(dplyr::mutate(dplyr::filter(expected, dist_code == "D1"), prop = dplyr::if_else(
        dose == "VaxB2", 1 + birth_seasonality$live_births[12] / sum(
          birth_seasonality$live_births[1:12]) * 0.05 * 12, prop)),
      compute_shift_prop(dplyr::mutate(vs_info, age = dplyr::if_else(dose == "VaxB2",
      1.05, age)), birth_seasonality = dplyr::filter(birth_seasonality, dist_code ==
        "D1")), tolerance = 1e-06)
    Output
      `class(old)`: "tbl_df"     "tbl" "data.frame"
      `class(new)`: "data.table"       "data.frame"

# doses shifting computation works (shift_doses)

    Code
      waldo::compare(expected_full, shift_doses(doses, shift_prop = shift_props),
      tolerance = 1e-06)
    Output
      `class(old)`: "tbl_df"     "tbl" "data.frame"
      `class(new)`: "data.table"       "data.frame"
      
      `attr(old, 'sorted')` is absent
      `attr(new, 'sorted')` is a character vector ('dist_code', 'year', 'live_births')

---

    Code
      waldo::compare(expected_partial, shift_doses(doses, shift_prop = shift_props,
        shift_mode = "partial"))
    Output
      `class(old)`: "tbl_df"     "tbl" "data.frame"
      `class(new)`: "data.table"       "data.frame"
      
      `attr(old, 'sorted')` is absent
      `attr(new, 'sorted')` is a character vector ('dist_code', 'year', 'live_births')

---

    Code
      waldo::compare(shift_doses(doses, shift_prop = compute_shift_prop(vs_info,
        birth_seasonality = birth_seasonality)), shift_doses(doses, vs_info = vs_info,
        birth_seasonality = birth_seasonality), tolerance = 1e-06)
    Output
      v No differences

