# Birth seasonality dummy data

A data frame containing dummy data for live births distribution across
the 12 months of a single year for
[fakeland](https://github.sacema.org/pviem/reference/fakeland.md)
administrative units.

## Usage

``` r
dummy_birth_seasonality
```

## Format

A data frame with 480 rows and 4 columns:

- prov_code, dist_code:

  `[character]` As defined in
  [dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md).

- month:

  `[integer]` As defined in
  [dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md).

- live_births:

  `[numeric]` As defined in
  [dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md).

## Source

Generated data for package examples

## Details

### Seasonality patterns

The `live_births` column can represent either:

- **Counts**: Actual monthly birth numbers

- **Proportions**: Relative birth distribution per administrative unit

### Assumptions

- Birth seasonality pattern is consistent across all years

- Pattern repeats annually

### Important notes

This dataset is not required, but if provided, it should contain 12 rows
per administrative unit (one for each month). It is used to adjust the
shifting in
[`shift_doses()`](https://github.sacema.org/pviem/reference/shift_doses.md)
for better seasonality representation when monthly routine immunization
data is not available. Values must be non-negative, each administrative
unit must have all months 1 through 12, and the values for each
administrative unit must have a positive total. Counts and proportions
are treated equivalently because
[`compute_shift_prop()`](https://github.sacema.org/pviem/reference/shift_doses.md)
normalizes them within each administrative unit.

## See also

[dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md),
[dummy_yearly_ri_data](https://github.sacema.org/pviem/reference/dummy_yearly_ri_data.md),
[`shift_doses()`](https://github.sacema.org/pviem/reference/shift_doses.md),
[`compute_shift_prop()`](https://github.sacema.org/pviem/reference/shift_doses.md),
[`validate_birth_seasonality()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)

## Examples

``` r
# View the data as a tibble (first rows and column types only)
if (requireNamespace("dplyr", quietly = TRUE)) {
  dplyr::as_tibble(dummy_birth_seasonality)
}
#> # A tibble: 480 × 4
#>    prov_code dist_code month live_births
#>    <chr>     <chr>     <int>       <dbl>
#>  1 PR_A      A01           1       4291 
#>  2 PR_A      A01           2       4132.
#>  3 PR_A      A01           3       4059.
#>  4 PR_A      A01           4       3695 
#>  5 PR_A      A01           5       3355.
#>  6 PR_A      A01           6       3035.
#>  7 PR_A      A01           7       2833.
#>  8 PR_A      A01           8       2946.
#>  9 PR_A      A01           9       3098.
#> 10 PR_A      A01          10       3350.
#> # ℹ 470 more rows

# Every district has one value per month
table(table(dummy_birth_seasonality$dist_code))
#> 
#> 12 
#> 40 

# Share of the country's births in each month
births <- tapply(
  dummy_birth_seasonality$live_births,
  dummy_birth_seasonality$month,
  sum
)
round(births / sum(births), 3)
#>     1     2     3     4     5     6     7     8     9    10    11    12 
#> 0.100 0.099 0.095 0.088 0.079 0.072 0.067 0.067 0.072 0.079 0.088 0.095 

# Validation fails with the default configuration, which expects a single
# administrative column, `dist_code`
try(validate_birth_seasonality(dummy_birth_seasonality))
#> Error in validate_birth_seasonality(dummy_birth_seasonality) : 
#>   Missing and/or unknown column(s) in 'birth_seasonality' data frame:
#> • column 'prov_code' is unknown

# It passes once pviem knows which columns identify the administrative units
config_pviem(admin = c("prov_code", "dist_code"))
validate_birth_seasonality(dummy_birth_seasonality)
```
