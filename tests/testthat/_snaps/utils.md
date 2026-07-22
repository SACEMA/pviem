# to_dt works

    Code
      waldo::compare(df, to_dt(df))
    Output
      `class(old)`: "data.frame"             
      `class(new)`: "data.table" "data.frame"

---

    Code
      waldo::compare(dt, to_dt(df))
    Output
      v No differences

---

    Code
      waldo::compare(dt, to_dt(dt))
    Output
      v No differences

---

    Code
      waldo::compare(to_dt(df), to_dt(dt))
    Output
      v No differences

---

    Code
      waldo::compare(df, to_dt(data.table::copy(df), in_place = TRUE))
    Output
      `class(old)`: "data.frame"             
      `class(new)`: "data.table" "data.frame"

---

    Code
      waldo::compare(df, to_dt(df, copy = TRUE, in_place = TRUE))
    Output
      `class(old)`: "data.frame"             
      `class(new)`: "data.table" "data.frame"

# .join_admin_cols works

    Code
      .join_admin_cols(admin_data, .unique = TRUE)
    Output
      [1] "P1:::D1" "P1:::D2" "P1:::D3" "P2:::D1" "P2:::D2" "P2:::D3"

