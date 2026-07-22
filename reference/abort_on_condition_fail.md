# Abort if a condition is FALSE

Abort if a condition is FALSE

## Usage

``` r
abort_on_condition_fail(condition, msg, .call = rlang::caller_env(), ...)
```

## Arguments

- condition:

  `[logical(1)]` If FALSE will trigger the error.

- msg:

  `[character(1)]` A string containing the error message to display if
  the condition is FALSE.

- .call:

  The same as `call` arg in
  [`rlang::abort()`](https://rlang.r-lib.org/reference/abort.html)

## Value

Throws an error if any validation fails, with descriptive messages or
returns invisibly 'TRUE'.
