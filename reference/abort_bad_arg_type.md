# Abort with a wrong argument type error

Abort with a wrong argument type error

## Usage

``` r
abort_bad_arg_type(
  arg,
  classes,
  null.ok = FALSE,
  must_msg = NULL,
  arg_name = NULL,
  .call = rlang::caller_env()
)
```

## Arguments

- arg:

  `[any(1)]` The argument to validate.

- classes:

  `[character]` Class names to check for inheritance with `inherits.`
  `arg` must inherit from any of the specified classes.

- null.ok:

  `[logical(1)]` Whether `arg` might be 'NULL' if 'TRUE' or not. Default
  to 'TRUE'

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
