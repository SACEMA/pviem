# Convert data frame to data.table

Convert a data frame to a data.table in place or by creating a copy.

## Usage

``` r
to_dt(df, copy = FALSE, in_place = FALSE)
```

## Arguments

- df:

  `[data.frame]` A data frame to be converted.

- copy:

  `[logical(1)]` If TRUE, forces creating a copy of the data frame as a
  data.table even if the input is already a data.table (default is
  FALSE).

- in_place:

  `[logical(1)]` If TRUE, convert the data frame to a data.table in
  place if `copy` is FALSE;

## Value

`[data.table]` A data.table representation of the input data frame.

## Details

A data.table copy is created if `copy` is TRUE or if `in_place` is FALSE
and the input is not already a data.table. If `in_place` is TRUE but the
input is not a data.table, it converts it to a data.table in place. In
any these cases, the original data.table is returned as it is.
