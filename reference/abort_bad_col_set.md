# Abort with a bad column type error

Abort with a bad column type error

## Usage

``` r
abort_bad_col_set(
  df,
  req_cols,
  df_name = NULL,
  is = c("missing", "unknown", "both"),
  .call = rlang::caller_env()
)
```

## Arguments

- df:

  `[data.table]` The data frame to validate. Should be a data.table
  object

- req_cols:

  `[character]` Contains the data required column names.

- df_name:

  `[character]` The data frame name to be printed in the error message
  for more clarity. Might be `NULL` meaning the validation is not on
  data.

- is:

  `['missing'|'unknown'|'both']` Indicates whether to check for missing
  or unknown columns or both.

- .call:

  The same as `call` arg in
  [`rlang::abort()`](https://rlang.r-lib.org/reference/abort.html)

## Value

Throws an error if any validation fails, with descriptive messages or
returns invisibly 'TRUE'.
