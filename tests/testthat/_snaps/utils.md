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

