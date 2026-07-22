# Calculate Population Immunity from Multiple Vaccines

Calculate the overall probability of being immune from any of n
vaccines, accounting for correlated immunity.

## Usage

``` r
calculate_multi_immunity(immunity_vector, rho_matrix = 0)
```

## Arguments

- immunity_vector:

  `[numeric]` Numeric vector. Population immunity levels from each
  vaccine (0-1).

- rho_matrix:

  `[matrix]` Numeric matrix. Correlation matrix for immunity between
  vaccines.

  - If a single number is provided, it is used for all pairs.

  - If NULL, independence is assumed (rho = 0 for all pairs).

## Value

A numeric value representing the proportion of individuals who get a
specific type of immunity
