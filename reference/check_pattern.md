# Check if a value matches a pattern

Check if a value matches a pattern

## Usage

``` r
check_pattern(value, patt, allow.na = FALSE, ignore.case = FALSE)
```

## Arguments

- value:

  `[character]` The value to check.

- patt:

  `[character]` The pattern to match against.

- allow.na:

  `[logical(1)]` If TRUE, removes NA values before checking.

- ignore.case:

  `[logical(1)]` If TRUE, ignores case when matching.

## Value

`[logical(1)]` TRUE if the value matches the pattern, FALSE otherwise.
