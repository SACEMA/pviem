# Validate live births data

**\[deprecated\]**

This function is deprecated as of version 0.2.0. Live births are now a
column of the routine immunization data, named by the `birth` argument
of
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md),
and are validated by
[`validate_ri_data()`](https://github.sacema.org/pviem/reference/validate_all_data.md).

## Usage

``` r
validate_live_births(live_births)
```

## Arguments

- live_births:

  `[data.frame]` Number of live births per administrative unit and year,
  as in
  [dummy_live_births](https://github.sacema.org/pviem/reference/dummy_live_births.md).

## Value

`TRUE` invisibly if the data are valid; an error otherwise.

## See also

[`validate_ri_data()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)

## Examples

``` r
# Deprecated: include live births in the routine immunization data instead
config_pviem(admin = "dist_code")
validate_live_births(dummy_live_births)
#> Warning: `validate_live_births()` was deprecated in pviem 0.2.0.
#> ℹ Please include live births data in the routine immunization data ('ri_data')
#>   with the column name specified in the 'birth' argument of config_pviem() and
#>   validate using validate_ri_data() instead.

# The replacement: the birth column is validated with the other columns
config_pviem(admin = c("prov_code", "dist_code"))
validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info)
```
