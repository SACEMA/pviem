# Preprocess vaccination schedule

Transform the vaccination schedule data frame to a format suitable for
further processing and convert the age to years.

## Usage

``` r
preprocess_vs_info(vs_info)
```

## Arguments

- vs_info:

  `[data.frame]` The vaccination schedule table structured as
  [dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md).

## Value

`[data.frame]` The vaccination schedule table structured as
[prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md).

## See also

[`preprocess_efficacy()`](https://github.sacema.org/pviem/reference/preprocess_efficacy.md),
[dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md),
[prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md),
[`compute_immunity_samples()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md)

## Examples

``` r
dummy_vs_info
#>   vaccine dose_num age age_unit
#> 1     OPV        0   0     week
#> 2     OPV        1   6     week
#> 3     IPV        1   6     week
#> 4     IPV        2   6    month

# Doses are identified by vaccine and dose number; ages are converted to years
preprocess_vs_info(dummy_vs_info)
#>    vaccine   dose       age
#>     <char> <char>     <num>
#> 1:     OPV   OPV0 0.0000000
#> 2:     OPV   OPV1 0.1153846
#> 3:     IPV   IPV1 0.1153846
#> 4:     IPV   IPV2 0.5000000
```
