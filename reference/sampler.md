# Sample missing values from a ratio

Fill missing values in a vector `target` by sampling from the ratio of
`target` to the denominator `reference`.

## Usage

``` r
sampler(
  target,
  reference,
  imputation_mode,
  sample_mode,
  bandwidth = 1,
  zero.rm = TRUE,
  .sampler_args = rlang::list2()
)
```

## Arguments

- target:

  `[numeric]` A vector with missing values to be filled (dose count). It
  must contain at least one non-missing value (and non-zero if
  `zero.rm = TRUE`).

- reference:

  `[numeric]` A vector with the same length as `target` used as the
  denominator.

- imputation_mode:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

- sample_mode:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

- bandwidth:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

- zero.rm:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

- .sampler_args:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

## Value

`[numeric]` `target` with missing values filled.

## Examples

``` r
target <- c(10, 12, NA, 24, NA, 20)
reference <- c(15, NA, 30, 16, 40, 25)
pviem:::sampler(target, reference, "stochastic", "uniform")
#> [1] 10 12 20 24 32 20
```
