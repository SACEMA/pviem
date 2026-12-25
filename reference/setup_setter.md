# Internal package setup setter and resetter functions for withr

These functions are used internally by
[`with_config()`](https://github.sacema.org/pviem/reference/config_pviem.md)
and
[`local_config()`](https://github.sacema.org/pviem/reference/config_pviem.md)
to temporarily modify the package's setup state.

## Usage

``` r
setup_setter(.setup)
```

## Arguments

- .setup:

  `[list]` A named list of new setup values to apply temporarily. The
  names should correspond to the arguments of
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).

## Value

`[list]` Same as `.setup` with the old setup values.
