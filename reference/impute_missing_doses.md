# Missing doses imputation

Impute missing doses based on the observed doses in `ri_data` with
respect to the target-reference pairs defined in `sample_pair` argument.
The imputation can be performed using different assumptions.

## Usage

``` r
impute_missing_doses(
  ri_data,
  ...,
  doses_ratio = deprecated(),
  sample_pair = NULL,
  imputation_mode = NULL,
  sample_mode = NULL,
  bandwidth = 1,
  zero.rm = TRUE,
  .sampler_args = rlang::list2()
)
```

## Arguments

- ri_data:

  `[data.frame]` Contains the routine immunization data as defined in
  [dummy_yearly_ri_data](https://github.sacema.org/pviem/reference/dummy_yearly_ri_data.md)
  or
  [dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md)
  (see **RI data section in details**).

- ...:

  Forces optional arguments to be passed by name and allows for future
  extensions without breaking existing code. Must be empty.

- doses_ratio:

  `[data.frame]` **\[deprecated\]** This argument is deprecated as of
  version 0.2.0 and will be removed in future versions. Ratios are now
  computed internally by this function, so there is no need to compute
  them separately.

- sample_pair:

  `[list<character(1) = character(1)>]` Named list mapping each dose
  column to impute (the name, called the target) to the column used as
  its denominator (the value, called the reference), e.g.
  `list(OPV1 = "live_births", IPV2 = "OPV1")`. Missing values of a
  target are imputed from the target/reference ratios. The reference may
  be the birth column or any other dose column. When `NULL`, the default
  from
  [`get_default_sample_pair()`](https://github.sacema.org/pviem/reference/get_default_sample_pair.md)
  is used: every dose column with missing values, divided by the birth
  column.

- imputation_mode:

  `['stochastic' | 'deterministic' | 'custom']` Indicates the imputation
  assumption to use when imputing missing doses (see **Imputation
  assumptions section in details**).

- sample_mode:

  `[character(1) | function(1)]` Indicates the sampling approach to use.
  The options to choose from, depend on the `imputation_mode` value (see
  **Imputation assumptions section in details**).

- bandwidth:

  `[numeric(1)]` Standard deviation of the Gaussian weights used when
  `sample_mode = "gaussian"`, in time steps (years, or months if
  `monthly = TRUE` in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)).
  A small value samples almost only the observations next to the missing
  value; a large value makes the weights nearly equal, as with
  `sample_mode = "uniform"`. Default 1.

- zero.rm:

  `[logical(1)]` If TRUE (default), zeros are removed during the
  imputation of missing doses.

- .sampler_args:

  `[list]` A list of additional arguments to pass to the custom sampling
  function when `imputation_mode = "custom"`. This allows users to
  provide extra parameters required by their custom sampling function
  without modifying the main function signature.

## Value

`[data.frame]` `ri_data` with missing values filled.

## Details

### RI data structure

The column names for administrative units, year, month (if applicable)
and birth cohort should match those defined in `admin`, `year`, `month`
(if `monthly = TRUE` in
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md))
and `birth` arguments in
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)
respectively. For instance, if `admin = c("province", "district")`, then
`ri_data` should contain two administrative unit columns named
`province` and `district`. `year`, `month` and `birth` columns should
also be named according to the corresponding arguments in
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).
In addition to these columns, `ri_data` should contain columns for each
vaccine dose following the naming convention defined in `vs_info` (e.g.,
"OPV0", "IPV1", etc.). Each of these columns should contain the number
of doses administered for that vaccine dose in each admin unit-year (or
admin unit-year-month if `monthly = TRUE` in
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)).

This data is allowed to have missing values (NA) only for vaccine dose
columns.

### Imputation assumptions

The imputation can be performed using different assumptions defined in
`imputation_mode` argument. The options are:

- `'stochastic'` (default): Impute missing values using the
  bootstrapping approach. The `sample_mode` argument options for this
  imputation assumption are:

  - `'uniform'` (default for this imputation assumption): Assumes equal
    probability of sampling a missing value from any observed value
    across the time period for a given administrative unit and vaccine
    dose.

  - `'position'`: Assigns higher sampling probability to observed values
    that are temporally closer to the missing value. This approach
    assumes that the vaccination patterns are more similar in closer
    years or months.

  - `'gaussian'`: Similar to `'position'` but applies Gaussian-shaped
    weights with mean 0 and standard deviation equal to `bandwidth`,
    providing a smooth decay in probability as temporal distance
    increases.

- `'deterministic'`: Impute missing values using the mean, the minimum
  or the maximum of the observed ratios. The `sample_mode` argument
  options for this imputation assumption are:

  - `'mean'` (default for this imputation mode): Impute missing values
    using the mean of all non-null ratios for each missing value.

  - `'min'`: Impute missing values using the minimum of all non-null
    ratios for each missing value.

  - `'max'`: Impute missing values using the maximum of all non-null
    ratios for each missing value.

- `'custom'`: Impute missing values using a custom function. In this
  case, the `sample_mode` argument should be a function with the format
  `fun(r, na_idx, notnull_idx, ...)` where:

  - `r`: is a numeric vector of ratios (computed based on `sample_pair`)
    of a specific vaccine dose in a specific administrative unit.

  - `na_idx`: is an integer vector of indices of missing values in `r`.

  - `notnull_idx`: is an integer vector of indices of non-missing and
    non-zero (if `zero.rm` is `TRUE`) values in `r`.

  - `...`: additional arguments passed to the function.

## Note

The imputation is not done directly on the dose counts but rather on the
ratios between target-reference pairs defined in `sample_pair` and the
result is multiplied by the reference value to obtain the imputed dose
count.

## See also

[`validate_ri_data()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`validate_sample_pair()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`get_default_sample_pair()`](https://github.sacema.org/pviem/reference/get_default_sample_pair.md),
[`shift_doses()`](https://github.sacema.org/pviem/reference/shift_doses.md),
[`compute_immunity_samples()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md),
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)

## Examples

``` r
# Map the administrative columns of the bundled datasets
config_pviem(admin = c("prov_code", "dist_code"))
ri_data <- dummy_yearly_ri_data
colSums(is.na(ri_data[c("OPV0", "OPV1", "IPV1", "IPV2")]))
#> OPV0 OPV1 IPV1 IPV2 
#>   47   27   98   91 

# Stochastic imputation (default): dose/live births ratios are resampled
# within each admin unit
imputed <- withr::with_seed(42, impute_missing_doses(ri_data))
head(imputed)
#>    prov_code dist_code  year  OPV0  OPV1  IPV1  IPV2 live_births
#>       <char>    <char> <int> <num> <num> <num> <num>       <num>
#> 1:      PR_A       A01  2010 42834 37177 40987 47469       42862
#> 2:      PR_A       A02  2010 34839 31967 42636 40567       39372
#> 3:      PR_A       A03  2010 43223 42298 45736 42955       50237
#> 4:      PR_A       A04  2010 45535 45180 49810 48807       49364
#> 5:      PR_A       A05  2010 48711 45808 47470 51370       51406
#> 6:      PR_A       A06  2010 50235 55359 44519 49800       49454
anyNA(imputed)
#> [1] FALSE

# Give a higher sampling probability to ratios from nearby years
imputed <- withr::with_seed(42, {
  impute_missing_doses(ri_data, sample_mode = "gaussian", bandwidth = 2)
})

# Deterministic imputation with the mean ratio
imputed <- impute_missing_doses(
  ri_data,
  imputation_mode = "deterministic",
  sample_mode = "mean"
)

# Impute only the IPV doses
ipv_pair <- list(IPV1 = "live_births", IPV2 = "live_births")
imputed <- withr::with_seed(42, {
  impute_missing_doses(ri_data, sample_pair = ipv_pair)
})
colSums(is.na(imputed[, c("OPV0", "OPV1", "IPV1", "IPV2")]))
#> OPV0 OPV1 IPV1 IPV2 
#>   47   27    0    0 

# Custom imputation with the median ratio
# (the function is first checked on random inputs)
median_ratio <- function(r, na_idx, notnull_idx, ...) {
  stats::median(r[notnull_idx])
}
imputed <- withr::with_seed(42, {
  impute_missing_doses(
    ri_data,
    imputation_mode = "custom",
    sample_mode = median_ratio
  )
})
```
