# Default values
## Missing doses imputation
imputation_mode_options <- c("stochastic", "deterministic", "custom")
sample_mode_options <- list(
  "stochastic" = c("uniform", "position", "gaussian"),
  "deterministic" = c("mean", "min", "max"),
  "custom" = NULL
)

## Dose shifting
shift_mode_options = c("full", "partial")

## Extra-doses handling
hed_pair_ref_options = c("birth", "previous")
hed_assumption_options = c("redistribute", "discard", "scale")

## Doses distribution
dd_assumption_options = c("organised", "random")
