# Sample missing values from observed values

Fill missing values in a vector `r` based on the non-null values using a
custom function.

## Usage

``` r
custom_sampler(r, na_idx, notnull_idx, fun, ...)
```

## Arguments

- na_idx:

  `[numeric]` A vector of indices of missing values in `r`.

- notnull_idx:

  `[numeric]` A vector of indices of non-null (exclude 0) values in `r`.

- fun:

  `[function(1)]` A function that takes as first three arguments `r`
  (ratios vector), `na_idx` (missing values index vector), and
  `notnull_idx` (non null values index vector) respectively and returns
  a vector of only sampled values.

## Value

A vector of length equal to the number of missing values in `r` with
sampled values.
