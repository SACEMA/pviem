# Get all administrative units neighbors

Retrieve the neighbors for each administrative unit in a shapefile up to
a specified level.

## Usage

``` r
get_neighbors(
  shapefile,
  admin_cols = dcolname,
  dcolname = deprecated(),
  ...,
  level = deprecated(),
  max_level = if (lifecycle::is_present(level)) level else Inf
)
```

## Arguments

- shapefile:

  `[sf::sf]` An `sf` object containing the administrative unit
  geometries (see
  [fakeland](https://github.sacema.org/pviem/reference/fakeland.md)).

- admin_cols:

  `[character]` A character vector of column names in the shapefile to
  be used for identifying the administrative units. The number of
  columns should be the same as the number of administrative columns
  defined `admin` in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)
  and in the same order. For example, if the administrative columns
  defined in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)
  are `admin1` and `admin2`, then `admin_cols` should be a character
  vector of length 2 containing the column names in the shapefile that
  correspond to `admin1` and `admin2` respectively.

- dcolname:

  `[character(1)]` **\[deprecated\]**. This argument is deprecated.
  Please use the `admin_cols` argument instead.

- ...:

  Forces optional arguments to be passed by name and allows for future
  extensions without breaking existing code. Must be empty.

- level:

  `[integer(1)]` **\[deprecated\]**. This argument is deprecated. Please
  use the `max_level` argument instead.

- max_level:

  `[integer(1)]` An integer specifying the maximum neighbor distance (in
  levels of adjacency) to retrieve. Default `Inf`: all levels. If a unit
  has fewer levels of neighbors than `max_level`, all of its levels are
  returned.

## Value

`[list<character(1) = list<character>>]` Named list specifying the list
of neighboring administrative units by level for each administrative
unit in `shapefile` as a list of character vectors. The names of the
outer list are the administrative unit identifiers (constructed by
joining the columns specified in `admin_cols`) and the values are lists
where each element is a vector of neighboring administrative unit
identifiers for a specific level up to the maximum level defined by
`max_level` or the maximum level possible if `max_level` is higher than
the maximum level possible. The nth element of the inner list
corresponds to the level n neighbors.

## Details

The function retrieves the direct neighbors for each administrative unit
in the `shapefile` object and then retrieves the subsequent level
neighbors recursively up to the specified/maximum level.

## See also

[`handle_extra_doses()`](https://github.sacema.org/pviem/reference/handle_extra_doses.md),
[`compute_immunity_samples()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md),
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)

## Examples

``` r
# Map the administrative columns of the bundled datasets
config_pviem(admin = c("prov_code", "dist_code"))

# Neighbours by adjacency level, named by joining the administrative columns
admin_cols <- c("admin1_code", "admin2_code")
neighbors <- get_neighbors(fakeland, admin_cols = admin_cols)
neighbors[["PR_A:::A01"]]
#> [[1]]
#> [1] "PR_A:::A03" "PR_A:::A06"
#> 
#> [[2]]
#> [1] "PR_A:::A02" "PR_A:::A07" "PR_C:::C05" "PR_A:::A08" "PR_A:::A09"
#> 
#> [[3]]
#> [1] "PR_A:::A05" "PR_C:::C07" "PR_D:::D01" "PR_D:::D09" "PR_A:::A04"
#> [6] "PR_C:::C02" "PR_C:::C03"
#> 
#> [[4]]
#> [1] "PR_C:::C06" "PR_C:::C04" "PR_D:::D04" "PR_D:::D05" "PR_D:::D08"
#> [6] "PR_D:::D06" "PR_B:::B06" "PR_C:::C01" "PR_E:::E05"
#> 
#> [[5]]
#>  [1] "PR_D:::D02" "PR_F:::F02" "PR_F:::F03" "PR_D:::D07" "PR_D:::D03"
#>  [6] "PR_B:::B03" "PR_B:::B04" "PR_B:::B01" "PR_E:::E02" "PR_E:::E03"
#> [11] "PR_E:::E04"
#> 
#> [[6]]
#> [1] "PR_F:::F04" "PR_F:::F01" "PR_B:::B02" "PR_B:::B05" "PR_E:::E01"
#> 

# Direct neighbours only
neighbors <- get_neighbors(fakeland, admin_cols = admin_cols, max_level = 1)
neighbors[["PR_A:::A01"]]
#> [[1]]
#> [1] "PR_A:::A03" "PR_A:::A06"
#> 

# With a single administrative column
config_pviem(admin = "dist_code")
neighbors <- get_neighbors(fakeland, admin_cols = "admin2_code", max_level = 2)
neighbors[["A01"]]
#> [[1]]
#> [1] "A03" "A06"
#> 
#> [[2]]
#> [1] "A02" "A07" "C05" "A08" "A09"
#> 
```
