# Calculate Joint Probability of Two Correlated Events

Calculate P(A ∩ B) for two events with correlation as follows: P(A ∩ B)
= P(A)P(B) + ρ sqrt(P(A)(1 - P(A))P(B)(1 - P(B)))

## Usage

``` r
.joint_prob(p_a, p_b, rho)
```

## Arguments

- p_a:

  `[numeric]` Probability of event A.

- p_b:

  `[numeric]` Probability of event B.

- rho:

  `[numeric]` Correlation coefficient between A and B (-1 \<= rho \<=
  1).

## Value

Numeric. The joint probability P(A ∩ B).
