# Shift doses to match birth cohort

- `shift_doses()`: Shift doses based on the vaccination schedule to
  match the birth cohort.

- `compute_shift_prop()`: Calculate shift proportions based on the
  vaccination schedule and the birth distribution to accommodate the
  birth cohort.

## Usage

``` r
shift_doses(
  ri_data,
  ...,
  shift_prop = NULL,
  shift_mode = "full",
  vs_info = NULL,
  birth_seasonality = NULL
)

compute_shift_prop(
  vs_info,
  dist_codes = deprecated(),
  ...,
  admin_info = NULL,
  birth_seasonality = NULL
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

- shift_prop:

  `[data.frame]` Contains the shift proportions for each vaccine dose in
  each administrative unit, computed using `compute_shift_prop()`.

- shift_mode:

  `['full' | 'partial']` Indicates the dose shifting assumption (see
  Shifting assumptions section in details).

- vs_info:

  `[data.frame]` The vaccination schedule table preprocessed with
  [`preprocess_vs_info()`](https://github.sacema.org/pviem/reference/preprocess_vs_info.md)
  which is structured as
  [prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md).
  [dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md)
  defines the structure of the raw format before preprocessing.

- birth_seasonality:

  `[data.frame]` Contains the birth distribution across the 12 months of
  a year for each administrative unit as defined in
  [dummy_birth_seasonality](https://github.sacema.org/pviem/reference/dummy_birth_seasonality.md).
  If `NULL`, a uniform distribution is assumed, meaning that the live
  births are evenly distributed across the 12 months.

- dist_codes:

  `[character]` **\[deprecated\]** Optional character vector of
  administrative unit codes. This argument is deprecated as of version
  0.2.0 and will be removed in a future version. Use the `admin_info`
  argument instead.

- admin_info:

  `[data.frame]` Optional data frame containing the administrative unit
  column(s) defined by `admin` argument in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).
  It can be any data containing those columns (e.g., `ri_data` or
  `birth_seasonality`). Required when `birth_seasonality` is not
  provided and `monthly = FALSE` (meaning yearly data) in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).

## Value

- `shift_doses()` `[data.table]`: The shifted doses with the same
  structure as `ri_data`.

- `compute_shift_prop()` `[data.table]`: The shift proportions for each
  vaccine and dose in each administrative unit (see Shift proportion
  calculation section in details).

## Details

### Shifting assumptions

The `shift_doses()` function shifts doses to match the birth cohort
based on the vaccination schedule. The shift is performed according to
the specified `shift_mode` which can be either:

- `'full'` (default): Shift doses using the whole proportion. With a
  proportion of 0.5, half of the doses recorded at a time point (year or
  month) are moved to the previous time point. With a proportion of
  1.25, 75% of the doses are moved back one time point and 25% are moved
  back two.

- `'partial'`: Shift doses using only the whole part of the proportion,
  so doses move back by whole time points only. With a proportion of 0.5
  nothing is shifted; with 1.25 all the doses are moved back one time
  point.

Doses are only moved backwards, so the most recent birth cohorts are
underestimated: the doses they receive after the last time point of the
data are not observed. Keep this in mind when interpreting them.

### Shift proportion calculation

When `monthly = TRUE` in
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md),
`compute_shift_prop()` calculates the shift proportions for each
month-dose-vaccine combination by converting the age at which the dose
is given in month. So the size of the output will be 12 (months) \*
number of doses \* number of vaccines. The output format is:

- month column: As defined `month` argument in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).

- `vaccine`, `dose`: as in `vs_info`.

- `prop`: Type numeric representing the proportion of the dose to be
  shifted to accommodate the birth cohort.

When `monthly = FALSE`, it calculates the shift proportions for each
admin-dose-vaccine combination by converting the age at which the dose
is given in year. So the size of the output will be number of admin
units \* number of doses \* number of vaccines. if `birth_seasonality`
is also provided, it is used to adjust the calculation; otherwise,
births are assumed to be uniformly distributed across the 12 months of a
year for all admin units. The output format is:

- admin columns: All administrative columns as defined in `admin` in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).

- `vaccine`, `dose`, `prop`: as in the previous output format.

## See also

[`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md),
[`handle_extra_doses()`](https://github.sacema.org/pviem/reference/handle_extra_doses.md),
[`compute_immunity_samples()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md),
[`validate_ri_data()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`validate_vs_info()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`validate_birth_seasonality()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)

## Examples

``` r
# Map the administrative columns of the bundled datasets
config_pviem(admin = c("prov_code", "dist_code"))
imputed <- withr::with_seed(42, impute_missing_doses(dummy_yearly_ri_data))

# Proportion of each dose to shift to the previous year, by admin unit
shift_prop <- compute_shift_prop(
  prep_dummy_vs_info,
  birth_seasonality = dummy_birth_seasonality
)
head(shift_prop)
#>    prov_code dist_code vaccine   dose      prop
#>       <char>    <char>  <char> <char>     <num>
#> 1:      PR_A       A01     OPV   OPV0 0.0000000
#> 2:      PR_A       A01     OPV   OPV1 0.1296698
#> 3:      PR_A       A01     IPV   IPV1 0.1296698
#> 4:      PR_A       A01     IPV   IPV2 0.4702403
#> 5:      PR_A       A02     OPV   OPV0 0.0000000
#> 6:      PR_A       A02     OPV   OPV1 0.1290395

# Without birth seasonality, births are assumed to be uniform across the year
head(compute_shift_prop(prep_dummy_vs_info, admin_info = imputed))
#>    prov_code dist_code vaccine   dose      prop
#>       <char>    <char>  <char> <char>     <num>
#> 1:      PR_A       A01     OPV   OPV0 0.0000000
#> 2:      PR_A       A01     OPV   OPV1 0.1153846
#> 3:      PR_A       A01     IPV   IPV1 0.1153846
#> 4:      PR_A       A01     IPV   IPV2 0.5000000
#> 5:      PR_A       A02     OPV   OPV0 0.0000000
#> 6:      PR_A       A02     OPV   OPV1 0.1153846

# Shift doses with precomputed proportions ...
shifted <- shift_doses(imputed, shift_prop = shift_prop)
head(shifted)
#> Key: <prov_code, dist_code, year, live_births>
#>    prov_code dist_code  year  IPV1  IPV2  OPV0  OPV1 live_births
#>       <char>    <char> <int> <num> <num> <num> <num>       <num>
#> 1:      PR_A       A01  2010 40809 44401 42834 37403       42862
#> 2:      PR_A       A01  2011 39444 38375 44935 39649       41429
#> 3:      PR_A       A01  2012 39060 41241 43244 43533       43461
#> 4:      PR_A       A01  2013 44230 47778 38402 36817       43097
#> 5:      PR_A       A01  2014 43816 41921 41949 38483       42742
#> 6:      PR_A       A01  2015 42057 40933 45877 44470       43190

# ... or let shift_doses() compute them, shifting only the whole part of
# each proportion (a proportion of 0.5 shifts nothing)
shifted <- shift_doses(
  imputed,
  vs_info = prep_dummy_vs_info,
  birth_seasonality = dummy_birth_seasonality,
  shift_mode = "partial"
)
head(shifted)
#> Key: <prov_code, dist_code, year, live_births>
#>    prov_code dist_code  year  IPV1  IPV2  OPV0  OPV1 live_births
#>       <char>    <char> <int> <num> <num> <num> <num>       <num>
#> 1:      PR_A       A01  2010 40987 47469 42834 37177       42862
#> 2:      PR_A       A01  2011 39617 40944 44935 38919       41429
#> 3:      PR_A       A01  2012 38286 35481 43244 44548       43461
#> 4:      PR_A       A01  2013 44257 47729 38402 36718       43097
#> 5:      PR_A       A01  2014 44051 47834 41949 37485       42742
#> 6:      PR_A       A01  2015 42235 35260 45877 45184       43190

# For monthly data, proportions only depend on the month
config_pviem(admin = c("prov_code", "dist_code"), monthly = TRUE)
head(compute_shift_prop(prep_dummy_vs_info))
#>    month vaccine   dose     prop
#>    <int>  <char> <char>    <num>
#> 1:     1     OPV   OPV0 0.000000
#> 2:     1     OPV   OPV1 1.384615
#> 3:     1     IPV   IPV1 1.384615
#> 4:     1     IPV   IPV2 6.000000
#> 5:     2     OPV   OPV0 0.000000
#> 6:     2     OPV   OPV1 1.384615
```
