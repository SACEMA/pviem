# Abort with a bad set error

Abort with a bad set error

## Usage

``` r
abort_bad_set(
  arg,
  req_set,
  arg_name = NULL,
  df_name = NULL,
  .call = rlang::caller_env()
)
```

## Arguments

- arg:

  `[any(1)]` The argument to validate.

- req_set:

  `[any]` Contains the required set of values.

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
