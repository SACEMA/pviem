# Abort if a function doesn't have a specific signature

Abort if a function doesn't have a specific signature

## Usage

``` r
abort_bad_function_signature(
  fun,
  required_args,
  test_cases = NULL,
  no_extra_args = FALSE,
  .call = rlang::caller_env()
)
```

## Arguments

- fun:

  `[function(1)]` - The function to validate

- required_args:

  `[character]` - The function's required argument names

- test_cases:

  `[test_case]` - A list of objects created with
  [`create_test_case()`](https://github.sacema.org/pviem/reference/create_test_case.md).

- .call:

  The same as `call` arg in
  [`rlang::abort()`](https://rlang.r-lib.org/reference/abort.html)

## Value

Throws an error if any validation fails, with descriptive messages or
returns invisibly 'TRUE'.
