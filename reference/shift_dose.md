# Shift doses to match birth cohort

Shift doses to match birth cohort based on the vaccination schedule

## Usage

``` r
shift_dose(doses, prop, ..., shift_mode = "full", dose = NULL, admin = NULL)
```

## Arguments

- doses:

  `[numeric]` A vector of doses of a specific vaccine given to babies in
  a given administrative unit. Each element corresponds to a specific
  time point. The values are assumed to be in the ascending order of the
  time.

- prop:

  `[numeric]` A vector of dose proportions to shift. It corresponds to
  `prop` column of the output of
  [`compute_shift_prop()`](https://github.sacema.org/pviem/reference/shift_doses.md).

- ...:

  Forces optional arguments to be passed by name and allows for future
  extensions without breaking existing code. Must be empty.

- shift_mode:

  As defined in
  [`shift_doses()`](https://github.sacema.org/pviem/reference/shift_doses.md).

- dose:

  `[character(1)]` The name of the dose being shifted. This is used for
  informative warning messages when the shift proportion is too large
  relative to the number of time points.

- admin:

  `[character]` The name of the administrative unit corresponding to the
  doses being shifted. This is used for informative warning messages
  when the shift proportion is too large relative to the number of time
  points.

## Value

`[numeric]` The shifted doses.
