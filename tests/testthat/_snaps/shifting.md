# dose shifting proportion computation works (compute_shift_prop)

    Code
      waldo::compare(expected, compute_shift_prop(vs_info, dist_codes = dcodes))
    Output
      `class(old)`: "tbl_df"     "tbl" "data.frame"
      `class(new)`: "data.table"       "data.frame"

---

    Code
      waldo::compare(expected, compute_shift_prop(vs_info, birth_seasonality = birth_seasonality))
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

# doses shifting computation works (shift_doses)

    Code
      waldo::compare(expected_full, shift_doses(doses, shift_props), tolerance = 1e-06)
    Output
      `class(old)`: "tbl_df"     "tbl" "data.frame"
      `class(new)`: "data.table"       "data.frame"
      
      `attr(old, 'sorted')` is absent
      `attr(new, 'sorted')` is a character vector ('dist_code', 'year', 'live_births')

---

    Code
      waldo::compare(expected_partial, shift_doses(doses, shift_props, shift_mode = "partial"))
    Output
      `class(old)`: "tbl_df"     "tbl" "data.frame"
      `class(new)`: "data.table"       "data.frame"
      
      `attr(old, 'sorted')` is absent
      `attr(new, 'sorted')` is a character vector ('dist_code', 'year', 'live_births')

