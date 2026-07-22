# Get current column mappings

Retrieves the current column mapping configuration set by
[`config_pviem()`](http://github.sacema.org/pviem/reference/config_pviem.md).

## Usage

``` r
get_pviem_config()
```

## Value

`[list]` Current column mappings, or `NULL` if
[`config_pviem()`](http://github.sacema.org/pviem/reference/config_pviem.md)
hasn't been called.

## See also

[`config_pviem()`](http://github.sacema.org/pviem/reference/config_pviem.md),
[`with_config()`](http://github.sacema.org/pviem/reference/with_config.md),
[`local_config()`](http://github.sacema.org/pviem/reference/with_config.md)

## Examples

``` r
# \donttest{
# Get default column mappings before setup
get_pviem_config()
#> $admin
#> [1] "dist_code"
#> 
#> $year
#> [1] "year"
#> 
#> $month
#> [1] "month"
#> 
#> $birth
#> [1] "live_births"
#> 
#> $monthly
#> [1] FALSE
#> 
with_config(list(admin = c("province", "district"), birth = "monthly_births"), {
  get_pviem_config()
})
#> $admin
#> [1] "province" "district"
#> 
#> $year
#> [1] "year"
#> 
#> $month
#> [1] "month"
#> 
#> $birth
#> [1] "monthly_births"
#> 
#> $monthly
#> [1] FALSE
#> 
# After with_config, mappings revert to default
get_pviem_config()
#> $admin
#> [1] "dist_code"
#> 
#> $year
#> [1] "year"
#> 
#> $month
#> [1] "month"
#> 
#> $birth
#> [1] "live_births"
#> 
#> $monthly
#> [1] FALSE
#> 
# }
```
