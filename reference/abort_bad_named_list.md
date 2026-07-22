# Abort if a list is unnamed or patially named

Abort if a list is unnamed or patially named

## Usage

``` r
abort_bad_named_list(
  arg,
  uniq_names = FALSE,
  arg_name = NULL,
  .call = rlang::caller_env()
)
```

## Arguments

- arg:

  `[any(1)]` The argument to validate.

- arg_name:

  `[character]` The argument name to be printed in the error message for
  more clarity. Might be `NULL` meaning the argument name will be
  retrieved from arg itself.

- .call:

  The same as `call` arg in
  [`rlang::abort()`](https://rlang.r-lib.org/reference/abort.html)

## Value

Throws an error if any validation fails, with descriptive messages or
returns invisibly 'TRUE'.
