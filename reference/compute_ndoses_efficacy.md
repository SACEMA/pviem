# Convert per-dose efficacy to n-doses efficacy

Calculates the n-doses efficacy from per-dose efficacy values

## Usage

``` r
compute_ndoses_efficacy(efficacy, ..., n_doses = NULL)
```

## Arguments

- efficacy:

  `[numeric]` A vector of per-dose efficacy values for a given vaccine.
  It is expected to be either a single value or a vector of length equal
  to `n_doses`. A single value assumes that the same efficacy applies to
  all doses. In this case, `n_doses` should be specified.

- n_doses:

  `[numeric(1)]` The number of doses to consider. If NULL, it will be
  set to the length of efficacy.

## Value

A vector of n-doses efficacy values.

## Examples

``` r
 pviem:::compute_ndoses_efficacy(c(0.4, 0.5)) #> [1] 0.4 0.7
#> [1] 0.4 0.7
 pviem:::compute_ndoses_efficacy(0.5, n_doses = 3) #> [1] 0.5 0.75 0.875
#> [1] 0.500 0.750 0.875
```
