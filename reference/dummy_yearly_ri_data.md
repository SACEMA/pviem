# Yearly routine immunization (RI) dummy data

A data frame containing dummy data for routine immunization (RI) across
[fakeland](https://github.sacema.org/pviem/reference/fakeland.md)
country's administrative units yearly for the period 2010 to 2020.

## Usage

``` r
dummy_yearly_ri_data
```

## Format

A data frame with 440 rows and 8 columns:

- prov_code, dist_code:

  `[character]` As defined in
  [dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md).

- year:

  `[integer]` As defined in
  [dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md).

- OPV0, OPV1, IPV1, IPV2:

  `[numeric]` As defined in
  [dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md)
  but per year.

- live_births:

  `[numeric]` As defined in
  [dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md)
  but per year.

## Source

Generated data for package examples

## Details

### Important notes

- Zero doses should be explicitly recorded as `0` (not missing)

- Missing values (`NA`) are allowed only for dose columns

### When to use yearly or monthly data

- **Yearly**: When monthly variation is not needed or data not available

- **Monthly**: For seasonality analysis or when birth seasonality is
  important

## See also

[dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md),
[dummy_birth_seasonality](https://github.sacema.org/pviem/reference/dummy_birth_seasonality.md),
[prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md),
[`compute_immunity_sample()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md),
[`validate_ri_data()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)

## Examples

``` r
# View the data as a tibble (first rows and column types only)
if (requireNamespace("dplyr", quietly = TRUE)) {
  dplyr::as_tibble(dummy_yearly_ri_data)
}
#> # A tibble: 440 × 8
#>    prov_code dist_code  year  OPV0  OPV1  IPV1  IPV2 live_births
#>    <chr>     <chr>     <int> <dbl> <dbl> <dbl> <dbl>       <dbl>
#>  1 PR_A      A01        2010 42834 37177 40987    NA       42862
#>  2 PR_A      A01        2011 44935 38919    NA 40944       41429
#>  3 PR_A      A01        2012 43244 44548 38286    NA       43461
#>  4 PR_A      A01        2013 38402 36718 44257 47729       43097
#>  5 PR_A      A01        2014 41949 37485 44051 47834       42742
#>  6 PR_A      A01        2015 45877 45184    NA 35260       43190
#>  7 PR_A      A01        2016 36508 39677    NA    NA       42730
#>  8 PR_A      A01        2017 39809 39263 41162 41060       42093
#>  9 PR_A      A01        2018 39704 33789    NA    NA       41547
#> 10 PR_A      A01        2019 40268 39653 40276 40029       43123
#> # ℹ 430 more rows

# Missing values are allowed in the dose columns only
doses <- c("OPV0", "OPV1", "IPV1", "IPV2")
colSums(is.na(dummy_yearly_ri_data[doses]))
#> OPV0 OPV1 IPV1 IPV2 
#>   47   27   98   91 

# Rough coverage of the first OPV dose: doses given per live birth
summary(dummy_yearly_ri_data$OPV1 / dummy_yearly_ri_data$live_births)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max.     NAs 
#>  0.6562  0.8562  0.9160  0.9190  0.9772  1.1507      27 

# Validation fails with the default configuration, which expects a single
# administrative column, `dist_code`
try(validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info))
#> Error in validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info) : 
#>   Missing and/or unknown column(s) in 'ri_data' data frame:
#> • column 'prov_code' is unknown

# It passes once pviem knows which columns identify the administrative units
config_pviem(admin = c("prov_code", "dist_code"))
validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info)
```
