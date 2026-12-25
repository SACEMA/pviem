# Handle extra doses

Manage extra doses across all administrative units across all the time
periods (years or months).

## Usage

``` r
handle_extra_doses(
  ri_data,
  ...,
  neighbors = NULL,
  max_level = 1,
  hed_assumption = "redistribute",
  in_place = FALSE,
  quiet = TRUE
)
```

## Arguments

- ri_data:

  `[data.frame]` Routine immunization data in the format required by
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).
  Missing values are permitted only in vaccine-dose columns.

- ...:

  Forces optional arguments to be passed by name and allows for future
  extensions without breaking existing code. Must be empty.

- neighbors:

  `[list<character(1) = list<character>>]` Named list specifying the
  list of neighboring administrative units by level for each
  administrative unit in the country shapefile. It is computed using
  [`get_neighbors()`](https://github.sacema.org/pviem/reference/get_neighbors.md).

- max_level:

  `[numeric(1)]` Controls how far extra doses can be redistributed,
  specifying the maximum neighbor distance (in levels of adjacency) to
  consider. For example, if `max_level = 1`, only immediate neighbors
  are considered for redistribution. If `max_level = 2`, neighbors up to
  two levels away are considered.

- hed_assumption:

  `['redistribute' | 'discard' | 'scale']` Indicates the assumption to
  use to deal with extra doses. Options are:

  - `'redistribute'` (default): Extra doses are redistributed
    proportionally (based on the number of unvaccinated children) to
    neighboring administrative units.

  - `'discard'`: Extra doses are discarded if they exceed the number of
    live births in the birth cohort.

  - `'scale'`: The number of live births is increased to match the
    number of available doses in case it is lower, assuming that the
    reported doses are accurate and the live births may be
    underestimated.

- in_place:

  `[logical(1)]` If TRUE, modifies the `ri_data` input data in place if
  it is a data.table object. If FALSE (default), modifies its copy.

- quiet:

  `[logical(1)]` If TRUE (default), suppresses warnings during the
  redistribution process. Otherwise, the function will print
  information, such as the total number of doses thrown away during the
  redistribution when `hed_assumption = "redistribute"`.

## Value

A data frame with extra doses handled. The columns are the same as the
input `ri_data`.

## Details

For each time point (year or month) and each specified dose, it computes
the extra-doses as `extra_doses = focus_dose - birth_cohort` with
`birth_cohort`, a numeric vector representing the number of babies born
in a specific administrative unit and time.

The function handles extra doses based on the specified
`hed_assumption`:

- For `hed_assumption = "redistribute"`, this function redistributes
  extra doses based to neighboring administrative units. To do that,
  extra doses are distributed to neighboring administrative units level
  by level:

  - Administrative units with surplus doses first attempt to allocate
    them to their immediate (first-level) neighbors.

  - If a neighbor cannot receive the full allocated share (e.g., the
    number of babies is insufficient), the maximum feasible number of
    doses is assigned, and the remaining surplus is carried forward to
    the next neighbor level.

  For each time point and vaccine dose, the redistribution process
  continues until one of the following conditions is met:

  1.  All extra doses have been redistributed.

  2.  No administrative units have remaining extra doses.

  3.  No eligible recipient administrative units are available.

  4.  The maximum neighbor level has been reached.

  This approach assumes the extra doses are due to migration of babies
  from neighboring administrative units.

- For `hed_assumption = "discard"`, this function discards extra doses
  for each administrative unit and time. This assumes that the live
  births are accurate and the extra doses come from over-reporting.

- For `hed_assumption = "scale"`, this function scales the number of
  live births to match the maximum number of doses across all vaccine
  doses for each administrative unit and time. This assumes that the
  reported doses are accurate and live birth data may be underestimated.

## See also

[`shift_doses()`](https://github.sacema.org/pviem/reference/shift_doses.md),
[`compute_immunity()`](https://github.sacema.org/pviem/reference/compute_immunity.md),
[`compute_immunity_samples()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md),
[`get_neighbors()`](https://github.sacema.org/pviem/reference/get_neighbors.md),
[`validate_ri_data()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)

## Examples

``` r
# Map the administrative columns of the bundled datasets
config_pviem(admin = c("prov_code", "dist_code"))
admin_cols <- c("admin1_code", "admin2_code")
neighbors <- get_neighbors(fakeland, admin_cols = admin_cols)
ri_data <- withr::with_seed(42, {
  dummy_yearly_ri_data |>
    impute_missing_doses() |>
    shift_doses(
      vs_info = prep_dummy_vs_info,
      birth_seasonality = dummy_birth_seasonality
    )
})

# Admin unit-years with more OPV0 doses than live births
sum(ri_data$OPV0 > ri_data$live_births)
#> [1] 125

# Redistribute extra doses to neighbours up to two levels away
# (admin units are processed in random order, hence the seed)
redistributed <- withr::with_seed(42, {
  handle_extra_doses(ri_data, neighbors = neighbors, max_level = 2)
})
sum(redistributed$OPV0 > redistributed$live_births)
#> [1] 0

# Discard extra doses ...
discarded <- handle_extra_doses(ri_data, hed_assumption = "discard")
sum(discarded$OPV0 > discarded$live_births)
#> [1] 0
# ... or scale live births up to the largest dose count
scaled <- handle_extra_doses(ri_data, hed_assumption = "scale")
sum(scaled$live_births) - sum(ri_data$live_births)
#> [1] 454744
```
