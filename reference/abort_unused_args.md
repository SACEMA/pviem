# Abort if ... contains unused arguments

Abort if ... contains unused arguments

## Usage

``` r
abort_unused_args(.call = rlang::caller_env())
```

## Arguments

- .call:

  The same as `call` arg in
  [`rlang::abort()`](https://rlang.r-lib.org/reference/abort.html)

## Value

Throws an error if any validation fails, with descriptive messages or
returns invisibly 'TRUE'.
