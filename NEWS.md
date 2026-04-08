# pviem (development version)

- All functions optional arguments are now required to be named. BREAKING CHANGE
- `workflow` vignette updated and three more vignettes added: `setup`, `data-requirements`, and `get-started` to provide a comprehensive guide for users.
- `summarize_immunity_samples()` function does now allow for aggregating immunity samples by different administrative level and time.
- `summarize_immunity_samples()` output does not contain birth column anymore. BREAKING CHANGE
- Added `with_config` and `local_config` to make it easy to change the configuration done by `config_pviem()` temporarily to allow for running code with different configurations without affecting the global configuration. See `?withr::withr` for more details about this kind of function. COMPLEMENT FOR #13
- Added `get_pviem_config()` to retrieve the current configuration set by `config_pviem()`.
- Improve the package documentations to make it more consistent.
- Package now requires R >= 4.4.0 to use the built-in `%||%` NULL coalescing operator. BREAKING CHANGE
- Fixed [#18](https://github.com/SACEMA/pviem/issues/18) -- Out-of-bounds error in `handle_extra_doses()` when `max_level` exceeds available admin unit levels.
- Additional internal improvements.
- Changed `rho` default from 0.5 to 0 in `compute_immunity_by_type()`, `compute_immunity_sample()`, and `compute_immunity_samples()`. BREAKING CHANGE
- Birth column in the birth seasonality data should be renamed to the birth column name specified in the `birth` argument of `config_pviem()`. BREAKING CHANGE
- Internal datasets: `prep_efficacy_default` renamed to `prep_dummy_efficacy`; `dummy_ri_data` deprecated (replaced by `dummy_monthly_ri_data` and `dummy_yearly_ri_data` with live births); `dummy_live_births` deprecated; `dummy_birth_seasonality` birth column renamed to `live_births` for consistency with `config_pviem()`. Deprecated data will be removed in future versions.
- `dose_ratios` argument in `compute_doses_ratio()` is now deprecated leading to the function itself being deprecated as well. This is due to the fact that `impute_missing_doses()` internally compute the ratio during its imputation. Make sure to include live births data in the routine immunization data (`ri_data`) with its column named according to `birth` argument in `config_pviem()`.
- In `impute_missing_doses()`, `ri_data` is now the only required and positional argument; the other arguments shall be named.
- `get_default_sample_pair(dose_names = NULL, ri_data = NULL)` is changed to `get_default_sample_pair(ri_data, ..., dose_names = NULL)`. So `ri_data` is now a required and positional argument and `dose_names` is still optional but should be named. The function now returns a default sample pair only for dose columns containing missing values among the dose columns specified in `dose_names` if provided or from all dose columns in `ri_data` if `dose_names` is not provided. If none of the dose columns contain missing values, the function returns an empty list. BREAKING CHANGE
- Fixed [#15](https://github.com/SACEMA/pviem/issues/15) -- `compute_doses_ratio()` only output now the ratio about doses defined in `sample_pair`. This leads to a clean output.
- live births data is now deprecated and should be included in the routine immunization data instead leading to `validate_live_births()` being updated accordingly.
- Arguments `dcolname` and `level` in `get_neighbors()` are now deprecated and replaced by `admin_cols` and `max_level` respectively. `admin_cols` must match elementwise the `admin` argument specified in `config_pviem()`. For instance if `admin_cols = c("admin1", "admin2")` and `admin = c("Province", "District")`, it means that `admin1` corresponds to `Province` and `admin2` corresponds to `District`. An error is raised when `admin_cols` does not have the same number of column names as `admin`.
- Performance improvements by avoiding unnecessary data.table conversions, computations and using some `data.table` optimizations features.
- `shift_doses()` now can take `vs_info` and `birth_seasonality` arguments directly. So no need to compute shift proportions separately with `compute_shift_prop()`.
- Update unit testing to account for the new changes.
- Fixed [#14](https://github.com/SACEMA/pviem/issues/14) -- Incorrect shift proportion calculation for doses with fractional ages < 1 month.
- Fixed [#13](https://github.com/SACEMA/pviem/issues/13) -- Added `config_pviem()` function for initial configuration to give users more control over the data column configuration and more. Admin, time, birth columns are now configurable through `config_pviem()`. It is now possible to do the computation monthly or yearly based on the `monthly` setting from `config_pviem()` and at various administrative levels set by `admin` argument. More configuration options will be added in future versions. NEW MAJOR FEATURE
- `dist_codes` argument is deprecated in favor of `admin_info` in `compute_shift_prop()`.

# pviem 0.1.2

## Bug Fixes

- Fixed numeric validation that incorrectly rejected scientific notation and large numbers
- Improved integer validation to accept double values with zero decimal part (e.g., 5.0, 10.00)
- Enhanced unit interval checking to properly handle boundary values (0 and 1)

## Internal Changes

- Replaced regex-based type validation with functional approach
- Added `check_type()` function for unified validation logic
- Expanded test coverage for numeric edge cases and validation scenarios

# pviem 0.1.1

## Bug Fixes

- **Corrected join logic for `data.table` operations.** (Fixes #8) The package now uses `inner join` where appropriate to prevent the accidental introduction of `NA` values. This corrects an issue where `left join` was used incorrectly in some areas, leading to inaccurate data integration.

## Improvements

- **Improved data validation.** All validation tests have been updated to reflect new, stricter data validation rules. The error messages for validation failures, particularly those related to the complex structure of efficacy data, are now more informative and user-friendly.
- All internal tests have been updated to align with the new data validation standards.
- The package's overall stability and robustness have been enhanced through these changes.

# pviem 0.1.0

## Major Features

This first public release provides a comprehensive pipeline for polio immunity estimation from routine immunization data.

### Core Immunity Estimation Pipeline

The package implements a complete workflow for immunity estimation:

- **Missing Data Handling**: `impute_missing_doses()` with multiple imputation strategies ('stochastic', 'deterministic', 'custom') using `sample_mode` for sampling behavior
- **Dose Timing Adjustment**: `shift_doses()` aligns dose counts with birth cohorts using shift proportions from `compute_shift_prop()`
- **Data Consistency Enforcement**: `handle_extra_doses()` manages logical inconsistencies in dose counts
- **Immunity Calculation**:
  - `compute_immunity()` estimates immunity by vaccine
  - `compute_immunity_by_type()` aggregates across vaccines by immunity type
- **Uncertainty Quantification**:
  - `compute_immunity_samples()` generates multiple estimation samples
  - `summarize_immunity_samples()` provides summary statistics

### Comprehensive Data Validation Framework

Complete data validation system with `validate_*()` functions:

- **Core Data Types:**
  - `validate_ri_data()` - Routine immunization data
  - `validate_vs_info()` - Vaccination schedule information
  - `validate_live_births()` - Birth count data
  - `validate_birth_seasonality()` - Monthly birth distributions
- **Parameter Validation:**
  - `validate_sample_pair()` - Dose pairs for imputation
  - `validate_vax_imm_type()` - Vaccine immunity type mappings
- **Complete Workflow Validation:**
  - `validate_all_data()` - Validates all inputs and parameters together

### Flexible Modeling Assumptions

Key parameters allow users to specify different methodological assumptions:

- **Data Imputation:**
  - `imputation_mode`: Strategies for handling missing dose data ('stochastic', 'deterministic', 'custom')
  - `sample_mode`: Sampling behavior within each imputation mode
- **Dose Management:**
  - `hed_assumption`: Approaches for handling extra doses ('redistribute', 'discard', 'scale')
  - `dd_assumption`: Dose receipt patterns ('organised', 'random')
- **Immunity Modeling:**
  - `vax_imm_type` & `rho`: Vaccine immunity types and correlation structures

## New Functions

### Main Pipeline Functions

- `impute_missing_doses()` - Flexible missing dose imputation with multiple modes and sampling options
- `shift_doses()` - Aligns dose counts with birth cohorts based on vaccination schedules
- `handle_extra_doses()` - Ensures dose count consistency
- `compute_immunity()` - Estimates immunity levels by vaccine
- `compute_immunity_by_type()` - Aggregates immunity by type (mucosal/humoral)
- `compute_immunity_sample()` - Single pipeline execution
- `compute_immunity_samples()` - Multiple sample generation
- `summarize_immunity_samples()` - Results aggregation

### Supporting Functions

- `compute_doses_ratio()` - Calculates ratios for imputation
- `compute_shift_prop()` - Computes dose shifting proportions for birth cohort alignment
- `get_default_sample_pair()` - Determines default dose pairs
- `get_neighbors()` - Defines district adjacency for redistribution
- `preprocess_efficacy()` - Prepares vaccine efficacy data
- `preprocess_vs_info()` - Processes vaccination schedule information

### Data Validation Suite

- `validate_ri_data()`, `validate_vs_info()`, `validate_live_births()`, `validate_birth_seasonality()`
- `validate_sample_pair()`, `validate_vax_imm_type()`
- `validate_all_data()` - Comprehensive validation of entire workflow inputs

## Data Resources

- **Example Datasets:**
  - `dummy_ri_data` - Example routine immunization data
  - `dummy_vs_info` - Vaccination schedule information
  - `dummy_live_births` - Birth count data
  - `dummy_birth_seasonality` - Monthly birth distributions
  - `fakeland` - Complete fake country dataset for demonstration
- **Default Efficacy Estimates:**
  - `efficacy_default` - Default vaccine efficacy estimates for when country-specific data is unavailable
- **Preprocessed Data:**
  - `prep_dummy_vs_info` - Preprocessed vaccination schedule
  - `prep_efficacy_default` - Preprocessed default efficacy data

## Technical Implementation

- **Performance**: All core functions use `data.table` for efficient data manipulation
- **Documentation**: Comprehensive vignettes demonstrating complete workflows
- **Testing**: Full test coverage ensuring method consistency
- **User Experience**: Sensible defaults with flexible parameterization
- **Data Integrity**: Robust validation system ensures input data quality

## Key Methodological Features

- **Birth Cohort Alignment**: Dose shifting ensures children receiving specific doses are properly assigned to their birth cohorts
- **Flexible Imputation**: Multiple strategies for handling missing data with customizable sampling
- **Uncertainty Propagation**: Full quantification of uncertainty through multiple sampling approaches
- **Real-world Adaptability**: Handles common data issues like extra doses and missing values
- **Beyond Polio**: Framework designed for adaptability to other vaccine-preventable diseases

## Notes for Users

This initial release (0.1.0) provides a stable foundation for polio immunity estimation. The API is well-tested but may evolve based on user feedback. Please report any issues at the package repository whether you use it for polio or other vaccine-preventable diseases.
