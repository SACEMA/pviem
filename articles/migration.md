# Migrating from pviem 0.1.x to 0.2.x

If you are migrating from version 0.1.x to 0.2.x, please note the
following breaking changes:

- The package now requires `R >= 4.4.0`.
- Use
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)
  to set global configuration options especially for column names in
  your dataset. This function allows you to specify the column names for
  live births, administrative levels, time, and other key variables,
  ensuring that the package functions can correctly identify and process
  your data.
- Birth seasonality birth column name has changed from `births` to the
  column name specified in the `birth` argument of
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md),
  which defaults to `live_births` to have a consistent naming convention
  across datasets.
- [`get_default_sample_pair()`](https://github.sacema.org/pviem/reference/get_default_sample_pair.md)
  function signature has changed.
- Optional arguments (arguments with default values) in all functions
  should now be named. For example, instead of
  `compute_immunity(ri_data, efficacy, "organised")`, you should now use
  `compute_immunity(ri_data, efficacy, dd_assumption = "organised")`.
  This change was made to improve code readability and reduce the
  likelihood of errors when using functions with many arguments. We
  recommend using named arguments for all function calls to enhance
  clarity, even for required arguments.
- There are several deprecations the user will need to address when
  migrating to version 0.2.x, which are detailed in the documentation of
  the respective functions.
