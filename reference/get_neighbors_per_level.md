# Get an administrative unit's neighbors

Compute the neighbors of a given administrative unit up to a certain
level.

## Usage

``` r
get_neighbors_per_level(admin_unit, l1_neighbors, max_level = Inf)
```

## Arguments

- admin_unit:

  `[character(1)]` A string representing the administrative unit which
  neighbors to retrieve.

- l1_neighbors:

  `[character(1) = vector]` A named list of the direct (level 1
  neighbors) neighbors for each administrative unit. The names of the
  list should be the administrative unit codes and the values should be
  vectors of neighboring administrative unit codes.

- max_level:

  `[integer(1)]` An integer specifying the maximum neighbor distance (in
  levels of adjacency) to retrieve. Default is `Inf` meaning to the
  maximum level possible. We have the same behavior as `Inf` when the
  specified level cannot be reached for the given administrative unit.

## Value

`[list<character>>]` A list where each element is a vector of
administrative unit codes representing the neighbors for the given
administrative unit up to the specified/maximum level. The nth element
is the level n neighbors.

## Details

The function retrieves the neighbors for the given administrative unit
recursively in the `l1_neighbors` list up to a specified/maximum level.

## Note

An administrative unit A is considered a level 1 neighbor of
administrative unit B if they share a border. For level 2 or higher, the
function recursively retrieves neighbors of the previous level
neighbors. This is done such that a given administrative unit is not
included in its own list of neighbors and a neighbor does not in more
than one level. For each administrative unit, the neighbors retrieving
stops when there are no more neighbors to retrieve or the maximum level
is reached.
