# Sample missing values from observed values

Fill missing values in a vector `r` based on the non-null values and
their positions.

## Usage

``` r
positional_sampler(
  r,
  na_idx,
  notnull_idx,
  bandwidth = 1,
  method = c("position", "gaussian")
)
```

## Arguments

- na_idx:

  `[numeric]` A vector of indices of missing values in `r`.

- notnull_idx:

  `[numeric]` A vector of indices of non-null (exclude 0) values in `r`.

- bandwidth:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

- method:

  `['position'|'gaussian']` The sampling method.

## Value

A vector of length equal to the number of missing values in `r` with
sampled values.
