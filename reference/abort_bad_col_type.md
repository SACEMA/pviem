# Abort with a bad column type error

Abort with a bad column type error

## Usage

``` r
abort_bad_col_type(
  df,
  req_cols_type,
  df_name = NULL,
  ...,
  .call = rlang::caller_env()
)
```

## Arguments

- df:

  `[data.table]` The data frame to validate. Should be a data.table
  object

- req_cols_type:

  `[character(1) = vector]` Named list containing the data required
  columns as name and a character vector of the possible types for that
  column as value

- df_name:

  `[character]` The data frame name to be printed in the error message
  for more clarity. Might be `NULL` meaning the validation is not on
  data.

- ...:

  An optional vector of vaccine names to be passed to
  [`get_pattern()`](https://github.sacema.org/pviem/reference/get_pattern.md).

- .call:

  The same as `call` arg in
  [`rlang::abort()`](https://rlang.r-lib.org/reference/abort.html)

## Value

Throws an error if any validation fails, with descriptive messages or
returns invisibly 'TRUE'.
