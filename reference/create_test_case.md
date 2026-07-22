# Create a self-contained test case object.

Create a self-contained test case object.

## Usage

``` r
create_test_case(input_data, checks, description = NULL, ...)
```

## Arguments

- input_data:

  `[character(1) = any]` A named list of arguments for the function
  under test.

- checks:

  `[expression]` A list of unevaluated expressions to validate the
  output.

- description:

  `[character(1)]` A string describing the test case.

- ...:

  Additional named arguments for the function under test.

## Value

A list object representing a test case.
