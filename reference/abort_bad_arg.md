# Abort with a bad argument error

Abort with a bad argument error

## Usage

``` r
abort_bad_arg(arg, must, not = NULL, .call = rlang::caller_env())
```

## Arguments

- arg:

  `[any(1)]` The argument to validate.

- must:

  `[character(1)]` Describes what the argument must be.

- not:

  `[any(1)]` The actual value of the argument used to get the type of
  the argument.

- .call:

  The same as `call` arg in
  [`rlang::abort()`](https://rlang.r-lib.org/reference/abort.html)

## Value

Throws an error if any validation fails, with descriptive messages or
returns invisibly 'TRUE'.
