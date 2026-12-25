# Configure column mappings

**\[experimental\]**

Tell pviem which columns of your datasets play the roles it needs
(administrative units, year, month, live births) and whether the routine
immunization data are monthly. All the package functions use this
configuration.

- `config_pviem()` sets the configuration for the rest of the session.
  Settings not given are reset to their defaults.

- `get_pviem_config()` returns the active configuration.

- `with_config()` runs code with a temporary change, and
  `local_config()` makes a change that lasts until the current function
  or scope ends. Both change only the settings given in `new`, keep the
  others, and restore every setting to its previous value afterwards.

## Usage

``` r
config_pviem(
  ...,
  admin = "dist_code",
  year = "year",
  month = "month",
  birth = "live_births",
  monthly = FALSE
)

get_pviem_config()

with_config(new, code)

local_config(new = list(), .local_envir = parent.frame())
```

## Arguments

- ...:

  Forces optional arguments to be passed by name and allows for future
  extensions without breaking existing code. Must be empty.

- admin:

  `[character]` Column(s) identifying administrative units. Default
  `"dist_code"`. For multiple levels, provide from highest to lowest
  (i.e., `c("admin1", "admin2")`).

- year:

  `[character(1)]` Name of the year column (default `"year"`)

- month:

  `[character(1)]` Name of the month column (default `"month"`)

- birth:

  `[character(1)]` Name of live births column (default `"live_births"`)

- monthly:

  `[logical(1)]` Is RI data monthly? Default `FALSE` (yearly).

- new:

  `[list]` A named list of the settings to change temporarily. The names
  must be arguments of `config_pviem()`.

- code:

  `[any]` Code to run with the temporary configuration
  (`with_config()`).

- .local_envir:

  `[environment]` Environment whose end restores the configuration
  (`local_config()`). Default: the calling environment.

## Value

- `config_pviem()`: `[list]` The new configuration, invisibly.

- `get_pviem_config()`: `[list]` The active configuration.

- `with_config()`: The result of `code`.

- `local_config()`: `[list]` The previous configuration, invisibly.

## Details

### Purpose

This function creates a flexible interface between your data and PVIEM's
internal functions. Instead of forcing specific column names, you can
map your existing column names to the roles PVIEM expects.

### How it works

The default configuration is set when the package is loaded. A call to
`config_pviem()` replaces it for the rest of the R session, and all the
package functions (e.g.,
[`validate_all_data()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`compute_immunity_samples()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md))
then use these mappings.

### Data resolution modes

#### Monthly data (`monthly = TRUE`)

- **Requires**: `month` column in `ri_data`

- **Birth seasonality**: Not used (seasonality derived directly from
  monthly births)

- **Time identifier**: Combination of `year` + `month`

- **Uniqueness**: Each row must be unique by `admin` + `year` + `month`
  columns in the related datasets (e.g., RI data, birth seasonality
  data)

#### Yearly data (`monthly = FALSE`)

- **Requires**: `ri_data` must not contain a `month` column

- **Birth seasonality** (optional): Used for monthly distribution of
  yearly births. Should contain `month` and `birth` columns with monthly
  birth distribution (see
  [dummy_birth_seasonality](https://github.sacema.org/pviem/reference/dummy_birth_seasonality.md)).

- **Time identifier**: `year` only

- **Uniqueness**: Each row must be unique by `admin` + `year` columns in
  the related datasets (e.g., RI data, birth seasonality data)

## Important notes

1.  **Call this first**: Run `config_pviem()` before using any other
    function of the package, so that your data are read with the right
    columns. Otherwise the default configuration applies, which can
    cause validation errors or, worse, silently wrong results.

2.  **Match column names**: Ensure mapped column names exist in your
    data

3.  **Consistency**: Same mappings apply to all datasets (RI,
    seasonality, etc.)

4.  **Defaults**: The default mappings are set to match the data
    structures used in the package's version \<= 0.1.2.

## See also

[`validate_all_data()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`compute_immunity_samples()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md),
[dummy_yearly_ri_data](https://github.sacema.org/pviem/reference/dummy_yearly_ri_data.md),
[dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md),
[dummy_birth_seasonality](https://github.sacema.org/pviem/reference/dummy_birth_seasonality.md),
[`withr::with_()`](https://withr.r-lib.org/reference/with_.html) for how
`with_config()` and `local_config()` are built

## Examples

``` r
# The default configuration expects a single administrative column,
# `dist_code`, so the bundled data, which also have `prov_code`, fail
try(validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info))
#> Error in validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info) : 
#>   Missing and/or unknown column(s) in 'ri_data' data frame:
#> • column 'prov_code' is unknown

# Map the two administrative columns of the bundled data
config_pviem(admin = c("prov_code", "dist_code"))
validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info)

# Monthly data also need `monthly = TRUE`. Settings not given go back to
# their defaults, so `admin` must be given again.
config_pviem(admin = c("prov_code", "dist_code"), monthly = TRUE)
validate_ri_data(dummy_monthly_ri_data, prep_dummy_vs_info)

# Map your own column names, e.g. a birth column called `births`
ri_data <- dummy_yearly_ri_data
names(ri_data)[names(ri_data) == "live_births"] <- "births"
config_pviem(admin = c("prov_code", "dist_code"), birth = "births")
validate_ri_data(ri_data, prep_dummy_vs_info)

# The active configuration, or a single setting
get_pviem_config()
#> $admin
#> [1] "prov_code" "dist_code"
#> 
#> $year
#> [1] "year"
#> 
#> $month
#> [1] "month"
#> 
#> $birth
#> [1] "births"
#> 
#> $monthly
#> [1] FALSE
#> 
get_pviem_config()$birth
#> [1] "births"

# Temporarily change some settings for a block of code. The others, such as
# `admin` and `birth`, keep their current values.
with_config(list(monthly = TRUE), {
  get_pviem_config()$monthly
})
#> [1] TRUE
get_pviem_config()$monthly # Back to its previous value
#> [1] FALSE

# Change some settings until the end of a function
validate_monthly <- function(ri_data) {
  local_config(list(birth = "live_births", monthly = TRUE))
  validate_ri_data(ri_data, prep_dummy_vs_info)
}
validate_monthly(dummy_monthly_ri_data)
get_pviem_config()$birth # Back to its previous value
#> [1] "births"
```
