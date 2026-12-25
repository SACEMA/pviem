# Dummy routine immunization (RI) data

**\[deprecated\]**

This dataset is **deprecated** as of version 0.2.0 and will be removed
in future versions. Please use
[dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md)
or
[dummy_yearly_ri_data](https://github.sacema.org/pviem/reference/dummy_yearly_ri_data.md)
instead.

## Usage

``` r
dummy_ri_data
```

## Format

A data frame with 600 rows and 6 columns:

- dist_code:

  `[factor]` District unique identifier.

- year:

  `[integer]` Year doses were recorded.

- OPV0, OPV1, IPV1, IPV2:

  `[integer]` Number of doses distributed.

## Source

Generated data (deprecated)

## Details

### Migration guide

- **Setup**: Use
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)
  to specify column mappings and data structure (monthly vs yearly).

- **For monthly analysis**: Use `dummy_monthly_ri_data` (includes
  `month` column)

- **For yearly analysis**: Use `dummy_yearly_ri_data` (yearly
  aggregates)

- **Live births**: Now included in RI data, not separate

### Why deprecated?

The new format provides:

1.  Clearer distinction between monthly and yearly data

2.  Province-level codes for hierarchical analysis

3.  Integrated live births column

## See also

[dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md),
[dummy_yearly_ri_data](https://github.sacema.org/pviem/reference/dummy_yearly_ri_data.md),
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)
