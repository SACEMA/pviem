# Get a pattern by name

Get a pattern by name

## Usage

``` r
get_pattern(name, which = NULL, ..., exact = FALSE)
```

## Arguments

- name:

  `[character(1)]` The name of the pattern to retrieve.

- which:

  `[character(1)]` The specific component to retrieve (e.g., "base",
  "regex", "description", "alias").

- ...:

  Additional arguments passed to the pattern regex and/or description in
  case they are functions.

- exact:

  `[logical(1)]` If TRUE, returns an exact match wrapped between `^` and
  `$`.

## Value

The requested pattern.
