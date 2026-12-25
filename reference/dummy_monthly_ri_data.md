# Monthly routine immunization (RI) dummy data

A data frame containing dummy data for routine immunization (RI) across
[fakeland](https://github.sacema.org/pviem/reference/fakeland.md)
country's administrative units monthly for the period 2010 to 2020.

## Usage

``` r
dummy_monthly_ri_data
```

## Format

A data frame with 5280 rows and 9 columns:

- prov_code, dist_code:

  `[character]` Administrative units identifiers (Province and District
  unique identifiers here). Matches `admin1_code` and `admin2_code` in
  [fakeland](https://github.sacema.org/pviem/reference/fakeland.md). For
  the user's data, these column names should be the same as those
  specified in `admin` argument of
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).
  The user does not need to have two columns as here to identify the
  administrative units. This design is mainly for the possibility to
  estimate immunity at different administrative levels (e.g., national,
  provincial, etc.). See
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)
  for more details about the column mappings and
  [`summarize_immunity_samples()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md)
  for how the administrative unit identifiers are used to compute
  immunity at different administrative levels.

- year:

  `[integer]` Year of vaccine administration (e.g., 2010).

- month:

  `[integer]` Month index (1 to 12). For the user's data, this column
  name should be the same as that specified in `month` argument of
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)
  if the `monthly` argument is set to `TRUE`.

- OPV0, OPV1, IPV1, IPV2:

  `[numeric]` Number of doses administered per month. Column format:
  `<vaccine><dose_num>` as per the preprocessed vaccine information
  table
  [prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md)
  `dose` column values. Not all dose names in the vaccination schedule
  table need to be present in the data, but those that are present
  should follow the requirements defined in
  [prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md)
  for `dose` column values.

- live_births:

  `[numeric]` Number of live births in the administrative unit per
  month. For the user's data, this column name should be the same as
  that specified in `birth` argument of
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).

## Source

Generated data for package examples

## Important notes

- Monthly data provides finer temporal resolution for seasonality
  analysis

- Zero doses should be explicitly recorded as `0` (not missing)

- Missing values (`NA`) are allowed only for dose columns

## See also

[dummy_yearly_ri_data](https://github.sacema.org/pviem/reference/dummy_yearly_ri_data.md),
[dummy_birth_seasonality](https://github.sacema.org/pviem/reference/dummy_birth_seasonality.md),
[prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md),
[`compute_immunity_sample()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md),
[`validate_ri_data()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)

## Examples

``` r
# View the data as a tibble (first rows and column types only)
if (requireNamespace("dplyr", quietly = TRUE)) {
  dplyr::as_tibble(dummy_monthly_ri_data)
}
#> # A tibble: 5,280 × 9
#>    prov_code dist_code  year month  OPV0  OPV1  IPV1  IPV2 live_births
#>    <chr>     <chr>     <int> <int> <dbl> <dbl> <dbl> <dbl>       <dbl>
#>  1 PR_A      A01        2010     1  3881    NA  3653  3416        3932
#>  2 PR_A      A01        2010     2  2948  2532  4532    NA        4218
#>  3 PR_A      A01        2010     3  4751  3358  3359    NA        4281
#>  4 PR_A      A01        2010     4  4573  4052  3269    NA        4083
#>  5 PR_A      A01        2010     5  2675  1713    NA  2939        3300
#>  6 PR_A      A01        2010     6  3765  2894  2778    NA        3012
#>  7 PR_A      A01        2010     7  1735  1695  3199  3650        2559
#>  8 PR_A      A01        2010     8  2993  2729    NA    NA        2955
#>  9 PR_A      A01        2010     9  2071  2405  2837    NA        2944
#> 10 PR_A      A01        2010    10  4322  2161    NA  3776        3458
#> # ℹ 5,270 more rows

# Period covered and number of districts
range(dummy_monthly_ri_data$year)
#> [1] 2010 2020
length(unique(dummy_monthly_ri_data$dist_code))
#> [1] 40

# Missing values are allowed in the dose columns only
doses <- c("OPV0", "OPV1", "IPV1", "IPV2")
colSums(is.na(dummy_monthly_ri_data[doses]))
#> OPV0 OPV1 IPV1 IPV2 
#>  560  320 1176 1097 

# Validation fails with the default configuration, which expects yearly
# data and a single administrative column, `dist_code`
try(validate_ri_data(dummy_monthly_ri_data, prep_dummy_vs_info))
#> Error in validate_ri_data(dummy_monthly_ri_data, prep_dummy_vs_info) : 
#>   Missing and/or unknown column(s) in 'ri_data' data frame:
#> • columns 'prov_code' and 'month' are unknown

# It passes once pviem knows which columns identify the administrative
# units and that the data are monthly
config_pviem(admin = c("prov_code", "dist_code"), monthly = TRUE)
validate_ri_data(dummy_monthly_ri_data, prep_dummy_vs_info)
```
