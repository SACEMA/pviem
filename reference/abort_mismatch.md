# Abort with a bad match

Abort with a bad match

## Usage

``` r
abort_mismatch(
  arg,
  patt,
  must,
  arg_name = NULL,
  df_name = NULL,
  ignore.case = FALSE,
  .call = rlang::caller_env()
)
```

## Arguments

- arg:

  `[any(1)]` The argument to validate.

- patt:

  `[character(1)]` A regular expression pattern to match the argument
  against.

- must:

  `[character(1)]` A string describing what the argument must be.

- arg_name:

  `[character]` The argument name to be printed in the error message for
  more clarity. Might be `NULL` meaning the argument name will be
  retrieved from arg itself.

- df_name:

  `[character]` The data frame name to be printed in the error message
  for more clarity. Might be `NULL` meaning the validation is not on
  data.

- ignore.case:

  `[logical(1)]` Indicates whether to ignore case when matching the
  pattern.

- .call:

  The same as `call` arg in
  [`rlang::abort()`](https://rlang.r-lib.org/reference/abort.html)

## Value

Throws an error if any validation fails, with descriptive messages or
returns invisibly 'TRUE'.
