# Abort if time in a data frame are not consecutive by admin unit

Abort if time in a data frame are not consecutive by admin unit

## Usage

``` r
abort_non_consecutive_time(df, df_name, .call = rlang::caller_env())
```

## Arguments

- df:

  `[data.table]` The data frame to validate. Should be a data.table
  object

- df_name:

  `[character]` The data frame name to be printed in the error message
  for more clarity. Might be `NULL` meaning the validation is not on
  data.

- .call:

  The same as `call` arg in
  [`rlang::abort()`](https://rlang.r-lib.org/reference/abort.html)

## Value

Throws an error if any validation fails, with descriptive messages or
returns invisibly 'TRUE'.
