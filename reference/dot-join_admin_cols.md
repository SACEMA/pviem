# Join admin columns

Join admin columns to create a unique identifier.

## Usage

``` r
.join_admin_cols(
  dt,
  admin_cols = pviem_env$col_map$admin,
  sep = pviem_env$ADMIN_SEP,
  .unique = FALSE
)
```

## Arguments

- dt:

  `[data.frame]` A data.frame containing the administrative columns.

- admin_cols:

  `[character]` A vector of column names to join (default to all admin
  columns set in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)).

- sep:

  `[character(1)]` A separator to use when joining the columns (default
  is :::).

- .unique:

  `[logical(1)]` If TRUE, only unique combinations of the admin columns
  will be joined (default is FALSE).

## Value

A character vector representing the unique identifier for each row.
