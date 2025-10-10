# pviem (development version)

## New features

* `summarize_immunity_samples()` is the immunity estimates samples aggregation function.
* `compute_immunity_by_type()` is the immunity estimation by immunity type function.
* `impute_missing_doses()` is the new missing doses imputation function that replaces `boot_doses()` with additional imputation options grouped into 'stochastic', 'deterministic' and 'custom'. See its documentation for more details.
* `validate_*()` is a data validation function where `*` is the data it's designed to validate. This helps to enhance the data consistency with the package requirements.

## Minor improvements and bug fixes

* All package functions now use `data.table` syntax instead of tidyverse for better performance.
* Vignette rewritten in quarto version and updated to reflect new changes.
* `sample_pair` arg is now optional everywhere it's used. When not provided or `NULL`, default value is computed using `get_default_sample_pair()` with doses data column names combined with dose column entries from vaccination schedule information when possible to accurately retrieve the dose names.
* Issue making `cumpute_immunity_samples()` producing the same output for all samples fixed.
* Unit tests added to ensure consistency when making chages.

## Lifecycle changes

### Breaking changes

* `preprocess_vs()` is renamed `preprocess_vs_info()` for more clarity
* `hed_pair_ref` arg completely removed from all functions using it as its 'previous' is less realistic.
* `shift_prop_df` arg in `shift_doses()`, `compute_immunity_sample()` and `compute_immunity_samples()` functions is renamed to `shift_prop` and the `compute_shift_prop()` returned data's 'shift_prop' column renamed 'prop' to avoid confusion with the data frame itself.
* Routine Immunuzation data argument normalized to `ri_data` across all related functions.

### Deprecated

* `boot_doses()` function is now deprecated and replaced by `impute_missing_doses()`.
* `birth_distro` argument in `compute_shift_prop()` and `compute_immunity_samples()` is deprecated in favor of `birth_seasonality` which might provide either birth proportion or count.

# pviem 0.0.0

* Vigniette created to show the package fuctionality
* Added basic functionality
* Initial package setup