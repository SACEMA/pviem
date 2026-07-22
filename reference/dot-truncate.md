# Truncate vector

Truncate a vector to a specified number of elements for concise
printing.

## Usage

``` r
.truncate(x, n = 5, enclose = FALSE)
```

## Arguments

- x:

  `[vector]` A vector to be truncated.

- n:

  `[numeric(1)]` The maximum number of elements to display before
  truncation (default is 5).

- enclose:

  `[logical(1)]` Whether to enclose each element in single quotes
  (default is FALSE).

## Value

`[character(1)]` A string representation of the truncated vector.
