# Compute doses ratio for imputation

**\[deprecated\]**

This function is deprecated as of version 0.2.0:
[`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md)
now computes the ratios internally.

Calculate the ratios to be used for missing dose imputation using the
target-reference pairs in the `sample_pair` argument.

## Usage

``` r
compute_doses_ratio(
  ri_data,
  live_births = deprecated(),
  ...,
  sample_pair = NULL,
  dose_names = deprecated()
)
```

## Arguments

- ri_data:

  `[data.frame]` Routine immunization data in the format required by
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).
  Missing values are permitted only in vaccine-dose columns.

- live_births:

  `[data.frame]` **\[deprecated\]** Number of babies born in a given
  admin unit in a given year. This argument is deprecated as of version
  0.2.0. Please include the live births data in the routine immunization
  data (`ri_data`) instead with its column named according to `birth`
  argument in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).

- ...:

  Forces optional arguments to be passed by name and allows for future
  extensions without breaking existing code. Must be empty.

- sample_pair:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

- dose_names:

  `[character]` **\[deprecated\]**. A character vector of dose column
  names to compute the ratios for. This argument is deprecated as of
  version 0.2.0. Please provide the `sample_pair` argument or ensure
  that `ri_data` is validated to have the appropriate dose columns.

## Value

`[data.frame]` The ratios for each dose specified in `sample_pair`
names. The columns are the same as in `ri_data` with the addition of the
`birth` column defined in
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).

## Note

By dose, we mean the identifier of each given dose for each vaccine
which is the vaccine name and the dose number concatenated as described
in the `ri_data` argument.

## See also

[`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md)

## Examples

``` r
# Map the administrative columns of the bundled datasets
config_pviem(admin = c("prov_code", "dist_code"))

# Deprecated: impute_missing_doses() now computes the ratios internally
ratios <- compute_doses_ratio(dummy_yearly_ri_data)
#> Warning: `compute_doses_ratio()` was deprecated in pviem 0.2.0.
#> ℹ This function will be removed in the next major release. Please use directly
#>   'impute_missing_doses()' instead as it now computes the ratios internally.
head(ratios)
#>    prov_code dist_code  year      OPV0      OPV1      IPV1      IPV2
#>       <char>    <char> <int>     <num>     <num>     <num>     <num>
#> 1:      PR_A       A01  2010 0.9993467 0.8673650 0.9562550        NA
#> 2:      PR_A       A01  2011 1.0846267 0.9394144        NA 0.9882932
#> 3:      PR_A       A01  2012 0.9950070 1.0250109 0.8809277        NA
#> 4:      PR_A       A01  2013 0.8910597 0.8519851 1.0269160 1.1074785
#> 5:      PR_A       A01  2014 0.9814468 0.8770062 1.0306256 1.1191334
#> 6:      PR_A       A01  2015 1.0622135 1.0461681        NA 0.8163927
```
