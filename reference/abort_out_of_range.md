# Abort if an argument is out of a specified range

Abort if an argument is out of a specified range

## Usage

``` r
abort_out_of_range(
  arg,
  lower,
  upper,
  arg_name = NULL,
  df_name = NULL,
  .call = rlang::caller_env()
)
```

## Arguments

- arg:

  `[any(1)]` The argument to validate.

- lower:

  `[numeric(1)]` The lower bound of the range.

- upper:

  `[numeric(1)]` The upper bound of the range.

- arg_name:

  `[character]` The argument name to be printed in the error message for
  more clarity. Might be `NULL` meaning the argument name will be
  retrieved from arg itself.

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
