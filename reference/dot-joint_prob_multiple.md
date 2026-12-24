# Calculate joint probability for multiple events

Calculate the joint probability of multiple events given their
individual probabilities and a correlation matrix.

## Usage

``` r
.joint_prob_multiple(probs, rho_matrix)
```

## Arguments

- probs:

  `[numeric]` A numeric vector of probabilities, each value for an event

- rho_matrix:

  `[matrix]` Numeric matrix. Correlation matrix for immunity between
  vaccines.

  - If a single number is provided, it is used for all pairs.

  - If NULL, independence is assumed (rho = 0 for all pairs).

## Value

Numeric value of the joint probability of all events
