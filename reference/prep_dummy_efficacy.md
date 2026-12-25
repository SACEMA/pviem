# Preprocessed vaccine efficacy dummy data

A data frame containing the preprocessed vaccine efficacy data
(converted to n-doses efficacy estimates) using
[`preprocess_efficacy()`](https://github.sacema.org/pviem/reference/preprocess_efficacy.md)
and the vaccination schedule
[dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md).

## Usage

``` r
prep_dummy_efficacy
```

## Format

A data frame with 14 rows and 7 columns:

- serotype:

  `[character]` As in
  [efficacy_default](https://github.sacema.org/pviem/reference/efficacy_default.md).

- vaccine:

  `[character]` Vaccine name (e.g., 'OPV') extracted from
  `vaccine_type`. Must match the same column in
  [dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md)
  but can cover more vaccines than in the vaccination schedule.

- vaccine_type:

  `[character]` As in
  [efficacy_default](https://github.sacema.org/pviem/reference/efficacy_default.md).

- dose:

  `[character]` Dose identifier: `<vaccine><dose_num>` (e.g., 'OPV1').
  Must conform to the rules specified for the same column of
  [prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md)
  but may cover more doses than those specified in the vaccination
  schedule.

- efficacy:

  `[numeric]` n-doses efficacy value between 0 and 1.

- from, to:

  `[integer]` First/last year this vaccine type was used. May be `NA`
  meaning 'from/to anytime'.

## Source

Preprocessed
[efficacy_default](https://github.sacema.org/pviem/reference/efficacy_default.md)
using
[`preprocess_efficacy()`](https://github.sacema.org/pviem/reference/preprocess_efficacy.md)
and
[dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md)

## Details

### Preprocessing steps

The
[`preprocess_efficacy()`](https://github.sacema.org/pviem/reference/preprocess_efficacy.md)
function:

1.  Converts per-dose efficacy to n-doses format

2.  Broadcasts efficacy values across serotypes when combined serotype
    notation (e.g., PV13) is used.

3.  Validates dose consecutiveness

4.  Ensures efficacy values are between 0 and 1

### Important note

This dataset uses the dummy vaccination schedule
([dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md))
for preprocessing. For real analyses, users should preprocess
[efficacy_default](https://github.sacema.org/pviem/reference/efficacy_default.md)
with their own vaccination schedule using
[`preprocess_efficacy()`](https://github.sacema.org/pviem/reference/preprocess_efficacy.md).

## See also

[efficacy_default](https://github.sacema.org/pviem/reference/efficacy_default.md)
for raw efficacy data,
[`preprocess_efficacy()`](https://github.sacema.org/pviem/reference/preprocess_efficacy.md)
for preprocessing function,
[prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md)
for corresponding schedule,
[`validate_efficacy()`](https://github.sacema.org/pviem/reference/validate_all_data.md)
for validation function

## Examples

``` r
# View the preprocessed efficacy as a tibble (first rows and column types only)
if (requireNamespace("dplyr", quietly = TRUE)) {
  dplyr::as_tibble(prep_dummy_efficacy)
}
#> # A tibble: 14 × 7
#>    serotype vaccine vaccine_type dose  efficacy  from    to
#>    <chr>    <chr>   <chr>        <chr>    <dbl> <int> <int>
#>  1 PV1      OPV     tOPV         OPV0     0.39     NA  2015
#>  2 PV1      OPV     tOPV         OPV1     0.628    NA  2015
#>  3 PV2      OPV     tOPV         OPV0     0.39     NA  2015
#>  4 PV2      OPV     tOPV         OPV1     0.628    NA  2015
#>  5 PV1      OPV     bOPV         OPV0     0.63   2016    NA
#>  6 PV1      OPV     bOPV         OPV1     0.863  2016    NA
#>  7 PV1      IPV     IPV          IPV1     0.35     NA    NA
#>  8 PV1      IPV     IPV          IPV2     0.6      NA    NA
#>  9 PV1      IPV     IPV          IPV3     0.84     NA    NA
#> 10 PV1      IPV     IPV          IPV4     0.94     NA    NA
#> 11 PV2      IPV     IPV          IPV1     0.41     NA    NA
#> 12 PV2      IPV     IPV          IPV2     0.8      NA    NA
#> 13 PV2      IPV     IPV          IPV3     0.96     NA    NA
#> 14 PV2      IPV     IPV          IPV4     0.99     NA    NA

# Validate the preprocessed estimates (an error if they are invalid)
validate_efficacy(prep_dummy_efficacy, dummy_vs_info, preprocessed = TRUE)

# It is efficacy_default after preprocessing with the dummy schedule
prep <- preprocess_efficacy(efficacy_default, dummy_vs_info)
all.equal(as.data.frame(prep), prep_dummy_efficacy)
#> [1] TRUE

# A per-dose efficacy e becomes 1 - (1 - e)^n after n doses: bOPV has a
# per-dose efficacy of 0.63, so 2 doses (OPV0 and OPV1) give
1 - (1 - 0.63)^2
#> [1] 0.8631
```
