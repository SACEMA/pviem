# Preprocess vaccine efficacy data

Transforms the vaccine efficacy data to ensure that all vaccine efficacy
values are n-doses efficacy.

## Usage

``` r
preprocess_efficacy(efficacy, vs_info)
```

## Arguments

- efficacy:

  `[data.frame]` Vaccine doses efficacy estimates table which is
  structured as
  [efficacy_default](https://github.sacema.org/pviem/reference/efficacy_default.md).

- vs_info:

  `[data.frame]` The raw vaccination schedule table which is structured
  as
  [dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md)
  or the preprocessed table when applying
  [`preprocess_vs_info()`](https://github.sacema.org/pviem/reference/preprocess_vs_info.md)
  to the raw table, structured as
  [prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md).

## Value

`[data.frame]` Vaccine doses efficacy estimates table preprocessed which
is structured as
[prep_dummy_efficacy](https://github.sacema.org/pviem/reference/prep_dummy_efficacy.md).

## See also

[`preprocess_vs_info()`](https://github.sacema.org/pviem/reference/preprocess_vs_info.md),
[efficacy_default](https://github.sacema.org/pviem/reference/efficacy_default.md),
[prep_dummy_efficacy](https://github.sacema.org/pviem/reference/prep_dummy_efficacy.md),
[`compute_immunity_samples()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md)

## Examples

``` r
vs_info <- preprocess_vs_info(dummy_vs_info)

# Raw estimates mix per-dose and n-doses efficacy, and combined serotypes
# (e.g. 'PV12')
head(efficacy_default)
#>   serotype     type vaccine_type dose_num efficacy from   to
#> 1     PV12 per dose         tOPV        0     0.39   NA 2015
#> 2      PV1 per dose         bOPV        0     0.63 2016   NA
#> 3      PV1  n-doses          IPV        1     0.35   NA   NA
#> 4      PV1  n-doses          IPV        2     0.60   NA   NA
#> 5      PV1  n-doses          IPV        3     0.84   NA   NA
#> 6      PV1  n-doses          IPV        4     0.94   NA   NA

# Preprocessed: one row per serotype and dose, all expressed as n-doses efficacy
efficacy <- preprocess_efficacy(efficacy_default, vs_info)
head(efficacy)
#>    serotype vaccine vaccine_type   dose efficacy  from    to
#>      <char>  <char>       <char> <char>    <num> <int> <int>
#> 1:      PV1     OPV         tOPV   OPV0   0.3900    NA  2015
#> 2:      PV1     OPV         tOPV   OPV1   0.6279    NA  2015
#> 3:      PV2     OPV         tOPV   OPV0   0.3900    NA  2015
#> 4:      PV2     OPV         tOPV   OPV1   0.6279    NA  2015
#> 5:      PV1     OPV         bOPV   OPV0   0.6300  2016    NA
#> 6:      PV1     OPV         bOPV   OPV1   0.8631  2016    NA
```
