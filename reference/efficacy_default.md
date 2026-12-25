# Default vaccine efficacy estimates data

A data frame containing default vaccine efficacy estimates per serotype
for Poliovirus from published literature. Used as default when
user-provided efficacy data is unavailable and the study concerns
poliovirus `OPV` and `IPV` vaccines. This data also shows the vaccine
efficacy estimates in its raw format.

## Usage

``` r
efficacy_default
```

## Format

A data frame with 10 rows and 7 columns:

- serotype:

  `[character]` The disease serotype (Poliovirus in this case). Format:
  `<disease><number>` with `<disease>` being a string representing the
  disease (e.g., "PV" for Poliovirus) and `<number>` being 1, 2, ..., to
  distinguish serotypes, `<number>` can be a combination of numbers for
  multiple serotypes (e.g., "13" for PV1 and PV3).

- vaccine_type:

  `[character]` Vaccine variant. Format: `<prefix><vaccine>` where
  prefix distinguishes variants (e.g., "tOPV", "bOPV", "mOPV1").

- dose_num:

  `[integer]` Dose number (1, 2, 3, ...). Must conform to the rules
  specified for the `dose_num` column of
  [dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md).

- efficacy:

  `[numeric]` Efficacy value between 0 and 1.

- type:

  `[character]` Either 'per-dose' (measured per individual dose) or
  'n-doses' (measured per number of doses received). Case is ignored and
  the dash may be any separator, e.g. 'per dose' or 'n_doses' (this
  dataset uses 'per dose' and 'n-doses').

- from, to:

  `[integer]` First/last year this vaccine type was used. May be `NA`
  meaning 'from/to anytime'. This is used to handle historical vaccine
  changes (e.g., Poliovirus tOPV vaccine withdrawal in 2016).
  Overlapping vaccine use (e.g., tOPV and bOPV used in the same year) is
  not currently supported.

## Source

Estimates retrieved from peer-reviewed literature. The exact references
and their mapping to individual rows are not currently recorded in the
repository and should be added to make the dataset fully traceable.

## Details

### Efficacy interpretation

- **per-dose**: Efficacy applies to each individual dose. This is most
  of the time the same for all doses for the specific vaccine variant
  but is allowed to be different between doses as well. When the same,
  only the first dose needs to be specified.

- **n-dose**: Efficacy applies to the cumulative number of doses
  received. An efficacy value should be given for each dose for the
  corresponding vaccine variant and should be **non-decreasing** with
  the number of doses. For example, if the efficacy for 1 dose is 0.5,
  the efficacy for 2 doses should be at least 0.5 and so on.

### Serotype notation `<disease><number>`

`<disease>` should be consistent for all serotypes.

- `PV1`: Serotype 1 specific

- `PV3`: Serotype 3 specific

- `PV13`: Same efficacy applies to both serotypes 1 and 3. This is used
  when the efficacy is the same for more than one serotype for a given
  vaccine variant. This spares the user from having to specify the same
  efficacy value for each serotype separately which is also fine but
  might be more tedious.

If the disease has only one serotype or dealing with a single serotype,
the serotype can just be the `<disease>` (e.g., "PV") without the
number.

## See also

[prep_dummy_efficacy](https://github.sacema.org/pviem/reference/prep_dummy_efficacy.md)
for the preprocessed,
[`preprocess_efficacy()`](https://github.sacema.org/pviem/reference/preprocess_efficacy.md)
for preprocessing function,
[`validate_efficacy()`](https://github.sacema.org/pviem/reference/validate_all_data.md)
for validation function

## Examples

``` r
# View the raw efficacy estimates as a tibble (first rows and column types only)
if (requireNamespace("dplyr", quietly = TRUE)) {
  dplyr::as_tibble(efficacy_default)
}
#> # A tibble: 10 × 7
#>    serotype type     vaccine_type dose_num efficacy  from    to
#>    <chr>    <chr>    <chr>           <int>    <dbl> <int> <int>
#>  1 PV12     per dose tOPV                0     0.39    NA  2015
#>  2 PV1      per dose bOPV                0     0.63  2016    NA
#>  3 PV1      n-doses  IPV                 1     0.35    NA    NA
#>  4 PV1      n-doses  IPV                 2     0.6     NA    NA
#>  5 PV1      n-doses  IPV                 3     0.84    NA    NA
#>  6 PV1      n-doses  IPV                 4     0.94    NA    NA
#>  7 PV2      n-doses  IPV                 1     0.41    NA    NA
#>  8 PV2      n-doses  IPV                 2     0.8     NA    NA
#>  9 PV2      n-doses  IPV                 3     0.96    NA    NA
#> 10 PV2      n-doses  IPV                 4     0.99    NA    NA

# Validate the estimates against the raw schedule (an error if invalid)
validate_efficacy(efficacy_default, dummy_vs_info, preprocessed = FALSE)

# Efficacy type of each vaccine variant
table(efficacy_default$vaccine_type, efficacy_default$type)
#>       
#>        n-doses per dose
#>   IPV        8        0
#>   bOPV       0        1
#>   tOPV       0        1

# Preprocess them for a given schedule: n-dose efficacy per serotype
preprocess_efficacy(efficacy_default, dummy_vs_info)
#>     serotype vaccine vaccine_type   dose efficacy  from    to
#>       <char>  <char>       <char> <char>    <num> <int> <int>
#>  1:      PV1     OPV         tOPV   OPV0   0.3900    NA  2015
#>  2:      PV1     OPV         tOPV   OPV1   0.6279    NA  2015
#>  3:      PV2     OPV         tOPV   OPV0   0.3900    NA  2015
#>  4:      PV2     OPV         tOPV   OPV1   0.6279    NA  2015
#>  5:      PV1     OPV         bOPV   OPV0   0.6300  2016    NA
#>  6:      PV1     OPV         bOPV   OPV1   0.8631  2016    NA
#>  7:      PV1     IPV          IPV   IPV1   0.3500    NA    NA
#>  8:      PV1     IPV          IPV   IPV2   0.6000    NA    NA
#>  9:      PV1     IPV          IPV   IPV3   0.8400    NA    NA
#> 10:      PV1     IPV          IPV   IPV4   0.9400    NA    NA
#> 11:      PV2     IPV          IPV   IPV1   0.4100    NA    NA
#> 12:      PV2     IPV          IPV   IPV2   0.8000    NA    NA
#> 13:      PV2     IPV          IPV   IPV3   0.9600    NA    NA
#> 14:      PV2     IPV          IPV   IPV4   0.9900    NA    NA
```
