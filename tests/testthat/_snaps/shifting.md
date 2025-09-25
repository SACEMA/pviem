# dose shifting proportion computation works (compute_shift_prop)

    Code
      waldo::compare(expected, compute_shift_prop(vs_info, dist_codes = dcodes))
    Output
      v No differences

---

    Code
      waldo::compare(expected, compute_shift_prop(vs_info, birth_seasonality = birth_seasonality))
    Output
      v No differences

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
          names(old)    | names(new)       
      [1] "dist_code"   | "dist_code"   [1]
      [2] "year"        | "year"        [2]
      [3] "VaxA0"       - "live_births" [3]
      [4] "VaxA1"       - "VaxA0"       [4]
      [5] "VaxB1"       - "VaxA1"       [5]
      [6] "VaxB2"       - "VaxB1"       [6]
      [7] "live_births" - "VaxB2"       [7]

---

    Code
      waldo::compare(expected_partial, shift_doses(doses, shift_props, shift_mode = "partial"))
    Output
          names(old)    | names(new)       
      [1] "dist_code"   | "dist_code"   [1]
      [2] "year"        | "year"        [2]
      [3] "VaxA0"       - "live_births" [3]
      [4] "VaxA1"       - "VaxA0"       [4]
      [5] "VaxB1"       - "VaxA1"       [5]
      [6] "VaxB2"       - "VaxB1"       [6]
      [7] "live_births" - "VaxB2"       [7]

