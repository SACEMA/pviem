# Fake country shapefile for illustrations

A synthetic administrative boundary dataset for a fictional country
called "Fakeland", designed for package demonstration, testing, and
example workflows.

## Usage

``` r
fakeland
```

## Format

An [`sf`](https://r-spatial.github.io/sf/reference/sf.html) data frame
with 40 rows, containing administrative boundaries at three levels:

- country:

  `[character]` Country name (constant: "Fakeland").

- admin1_code:

  `[character]` Province-level unique identifier (e.g., "PR_A", "PR_B").

- admin1_name:

  `[character]` Province name (e.g., "Province A", "Province B").

- admin2_code:

  `[character]` District-level unique identifier (e.g., "A01", "B03").

- admin2_name:

  `[character]` District name (e.g., "District 1 of Province A").

- geometry:

  `[sfc_POLYGON]` Polygon geometry for admin2 level.

## Source

Generated data for illustrative purposes

## Details

### Administrative hierarchy

Fakeland has 6 provinces and 40 districts. An excerpt of the hierarchy:

    Fakeland (country)
    ├── Province A (PR_A)
    │   ├── District A01
    │   ├── District A02
    │   └── ...
    ├── Province B (PR_B)
    │   ├── District B01
    │   └── ...
    └── ...

### Usage in package functions

This shapefile is used by:

- [`get_neighbors()`](https://github.sacema.org/pviem/reference/get_neighbors.md):
  For computing neighboring administrative units based on shared
  boundaries.

## See also

[dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md),
[dummy_yearly_ri_data](https://github.sacema.org/pviem/reference/dummy_yearly_ri_data.md),
[dummy_birth_seasonality](https://github.sacema.org/pviem/reference/dummy_birth_seasonality.md),
[dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md),
[prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md),
[efficacy_default](https://github.sacema.org/pviem/reference/efficacy_default.md),
[prep_dummy_efficacy](https://github.sacema.org/pviem/reference/prep_dummy_efficacy.md),
[`get_neighbors()`](https://github.sacema.org/pviem/reference/get_neighbors.md),
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)

## Examples

``` r
# Number of districts in each province
table(fakeland$admin1_code)
#> 
#> PR_A PR_B PR_C PR_D PR_E PR_F 
#>    9    6    7    9    5    4 

# Plot the administrative boundaries
if (requireNamespace("ggplot2", quietly = TRUE)) {
  ggplot2::ggplot(fakeland) +
    ggplot2::geom_sf(ggplot2::aes(fill = admin1_code)) +
    ggplot2::theme_minimal() +
    ggplot2::labs(title="Fakeland map", fill = "Admin1 code")
}
```
