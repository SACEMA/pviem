# Redistribute extra doses to neighboring administrative units for a given time point

Redistributes extra doses for a given time point based on neighboring
administrative unit availability.

## Usage

``` r
redistribute_extra_doses_per_time(
  admin_units,
  focus_time,
  focus_dose,
  birth_cohort,
  neighbors,
  max_level,
  quiet = TRUE
)
```

## Arguments

- admin_units:

  `[character]` A character vector of administrative unit identifiers
  corresponding to the order of the `focus_dose` and `birth_cohort`
  vectors.

- focus_time:

  `[numeric | list<numeric(1)>]` A numeric vector/list of length 1 for
  yearly data or 2 for monthly data representing the time point (year or
  year-month) for which to redistribute extra doses.

- focus_dose:

  `[dose = numeric]` A named numeric sequence representing the number of
  children who received the focus dose (which is the name) in each
  administrative unit for the focus time.

- birth_cohort:

  `[numeric]` A vector representing the number of babies born at a
  specific time point (birth cohort) and administrative unit.

- neighbors:

  As defined in
  [`handle_extra_doses()`](https://github.sacema.org/pviem/reference/handle_extra_doses.md).

- max_level:

  As defined in
  [`handle_extra_doses()`](https://github.sacema.org/pviem/reference/handle_extra_doses.md).

- quiet:

  As defined in
  [`handle_extra_doses()`](https://github.sacema.org/pviem/reference/handle_extra_doses.md).

## Value

`[numeric]` A vector of redistributed dose values for the focus time
across all administrative units.

## Details

See
[`handle_extra_doses()`](https://github.sacema.org/pviem/reference/handle_extra_doses.md)
for full details about redistribution behaviour.
