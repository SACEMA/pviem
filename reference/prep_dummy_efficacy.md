# Preprocessed vaccine efficacy dummy data

A data frame containing the preprocessed vaccine efficacy data
(converted to n-doses efficacy estimates) using
[`preprocess_efficacy()`](http://github.sacema.org/pviem/reference/preprocess_efficacy.md)
and the vaccination schedule
[dummy_vs_info](http://github.sacema.org/pviem/reference/dummy_vs_info.md).

## Usage

``` r
prep_dummy_efficacy
```

## Format

A data frame with 14 rows and 7 columns:

- serotype:

  `[character]` As in
  [efficacy_default](http://github.sacema.org/pviem/reference/efficacy_default.md).

- vaccine:

  `[character]` Vaccine name (e.g., 'OPV') extracted from
  `vaccine_type`. Must match the same column in
  [dummy_vs_info](http://github.sacema.org/pviem/reference/dummy_vs_info.md)
  but can cover more vaccines than in the vaccination schedule.

- vaccine_type:

  `[character]` As in
  [efficacy_default](http://github.sacema.org/pviem/reference/efficacy_default.md).

- dose:

  `[character]` Dose identifier: `<vaccine><dose_num>` (e.g., 'OPV1').
  Must conform to the rules specified for the same column of
  [prep_dummy_vs_info](http://github.sacema.org/pviem/reference/prep_dummy_vs_info.md)
  but may cover more doses than those specified in the vaccination
  schedule.

- efficacy:

  `[numeric]` n-doses efficacy value between 0 and 1.

- from, to:

  `[integer]` First/last year this vaccine type was used. May be `NA`
  meaning 'from/to anytime'.

## Source

Preprocessed
[efficacy_default](http://github.sacema.org/pviem/reference/efficacy_default.md)
using
[`preprocess_efficacy()`](http://github.sacema.org/pviem/reference/preprocess_efficacy.md)
and
[dummy_vs_info](http://github.sacema.org/pviem/reference/dummy_vs_info.md)

## Details

### Preprocessing Steps

The
[`preprocess_efficacy()`](http://github.sacema.org/pviem/reference/preprocess_efficacy.md)
function:

1.  Converts per-dose efficacy to n-doses format

2.  Broadcasts efficacy values across serotypes when combined serotype
    notation (e.g., PV13) is used.

3.  Validates dose consecutiveness

4.  Ensures efficacy values are between 0 and 1

### Important Note

This dataset uses the dummy vaccination schedule
([dummy_vs_info](http://github.sacema.org/pviem/reference/dummy_vs_info.md))
for preprocessing. For real analyses, users should preprocess
[efficacy_default](http://github.sacema.org/pviem/reference/efficacy_default.md)
with their own vaccination schedule using
[`preprocess_efficacy()`](http://github.sacema.org/pviem/reference/preprocess_efficacy.md).

## See also

[efficacy_default](http://github.sacema.org/pviem/reference/efficacy_default.md)
for raw efficacy data,
[`preprocess_efficacy()`](http://github.sacema.org/pviem/reference/preprocess_efficacy.md)
for preprocessing function,
[prep_dummy_vs_info](http://github.sacema.org/pviem/reference/prep_dummy_vs_info.md)
for corresponding schedule,
[`validate_efficacy()`](http://github.sacema.org/pviem/reference/validate_all_data.md)
for validation function

## Examples

``` r
# \donttest{
# View efficacy
head(prep_dummy_efficacy)
#>   serotype vaccine vaccine_type dose efficacy from   to
#> 1      PV1     OPV         tOPV OPV0   0.3900   NA 2015
#> 2      PV1     OPV         tOPV OPV1   0.6279   NA 2015
#> 3      PV2     OPV         tOPV OPV0   0.3900   NA 2015
#> 4      PV2     OPV         tOPV OPV1   0.6279   NA 2015
#> 5      PV1     OPV         bOPV OPV0   0.6300 2016   NA
#> 6      PV1     OPV         bOPV OPV1   0.8631 2016   NA

# Validate preprocessed efficacy estimates data
validate_efficacy(prep_dummy_efficacy, dummy_vs_info, preprocessed = TRUE)

# Check efficacy ranges
summary(prep_dummy_efficacy$efficacy)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>  0.3500  0.4575  0.6290  0.6728  0.8573  0.9900 
# }
```
