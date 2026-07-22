# Get data specifications based on column mappings

Generate data specifications for different data types based on the
current column mappings. This function uses the column mappings to
create a list of data specifications for various data types.

## Usage

``` r
get_data_specs(col_map = pviem_env$col_map)
```

## Arguments

- col_map:

  `[list]` Column mappings, typically from `pviem_env$col_map`.

## Value

A list of data specifications for different data types, including
variable types, required columns, and raw columns.
