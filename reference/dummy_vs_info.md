# Vaccination schedule dummy table

A data frame containing dummy data for the vaccination schedule in
[fakeland](https://github.sacema.org/pviem/reference/fakeland.md)
country in its raw format, specifying when each vaccine dose should be
administered.

## Usage

``` r
dummy_vs_info
```

## Format

A data frame with 4 rows and 4 columns:

- vaccine:

  `[character]` Vaccine name (e.g., 'OPV', 'IPV').

- dose_num:

  `[numeric]` Whole-number dose number (0, 1, 2, ...).

- age:

  `[numeric]` Age at which the dose is given.

- age_unit:

  `[character]` Unit of age: 'week', 'month', or 'year'.

## Source

Generated data for package examples

## Details

### Schedule validation rules

1.  Dose numbers must be:

- consecutive starting from 0 or 1 for each vaccine (e.g., 0, 1, 2 or 1,
  2, 3)

- one digit numbers (0-9) assuming that vaccination schedules rarely
  have more than 9 doses per vaccine.

1.  Ages should be non-decreasing with dose number

2.  Age units should be one of 'week', 'month', or 'year'
    case-insensitive.

See **Validation rules** section in
[`validate_vs_info()`](https://github.sacema.org/pviem/reference/validate_all_data.md)
for more details on validation rules.

### This dataset

    vaccine | dose_num | age | age_unit
    --------|----------|-----|----------
    OPV     | 0        | 0   | week     (birth dose)
    OPV     | 1        | 6   | week     (6 weeks)
    IPV     | 1        | 6   | week     (6 weeks)
    IPV     | 2        | 6   | month    (6 months)

## See also

[prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md)
for preprocessed version,
[`preprocess_vs_info()`](https://github.sacema.org/pviem/reference/preprocess_vs_info.md)
for preprocessing function,
[`validate_vs_info()`](https://github.sacema.org/pviem/reference/validate_all_data.md)
for validation function

## Examples

``` r
# View the raw schedule as a tibble (first rows and column types only)
if (requireNamespace("dplyr", quietly = TRUE)) {
  dplyr::as_tibble(dummy_vs_info)
}
#> # A tibble: 4 × 4
#>   vaccine dose_num   age age_unit
#>   <chr>      <dbl> <dbl> <chr>   
#> 1 OPV            0     0 week    
#> 2 OPV            1     6 week    
#> 3 IPV            1     6 week    
#> 4 IPV            2     6 month   

# Validate the raw schedule (an error if it is invalid)
validate_vs_info(dummy_vs_info, preprocessed = FALSE)

# Preprocess it: ages in years and one `dose` identifier per dose
preprocess_vs_info(dummy_vs_info)
#>    vaccine   dose       age
#>     <char> <char>     <num>
#> 1:     OPV   OPV0 0.0000000
#> 2:     OPV   OPV1 0.1153846
#> 3:     IPV   IPV1 0.1153846
#> 4:     IPV   IPV2 0.5000000
```
