# Create Correlation Matrix from Vector

Create a correlation matrix from a vector of correlations.

## Usage

``` r
.create_corr_matrix_from_vector(rho_vector, n)
```

## Arguments

- rho_vector:

  `[numeric]` The upper triangle of a correlation matrix, supplied
  column-wise. Its length should be equal to the total number of unique
  pairs of `n` events which is `n(n-1)/2`. The values should be each
  event correlation with all events it's not correlated yet. For
  example, for `n = 4` we should have
  `rho_vector = [corr12, corr13, corr14, corr23, corr24, corr34]`.

- n:

  `[numeric(1)]` A numeric value representing the matrix size/the number
  of events.

## Value

A correlation matrix of dimension `n x n`.
