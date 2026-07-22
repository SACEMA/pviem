# Abort when a set is empty

Abort when a set is empty

## Usage

``` r
abort_empty_set(
  set,
  arg_name,
  must = NULL,
  na.rm = TRUE,
  .call = rlang::caller_env()
)
```

## Arguments

- set:

  `[any]` The set to check.

- arg_name:

  `[character]` The argument name to be printed in the error message for
  more clarity. Might be `NULL` meaning the argument name will be
  retrieved from arg itself.

- must:

  `[character(1)]` Describes what the argument must be.

- na.rm:

  `[logical(1)]` 'TRUE' if NA should be considered as 'NULL' (empty).

- .call:

  The same as `call` arg in
  [`rlang::abort()`](https://rlang.r-lib.org/reference/abort.html)

## Value

Throws an error if any validation fails, with descriptive messages or
returns invisibly 'TRUE'.
