# Package index

## Configuration

Tell pviem which columns of your data identify the administrative units,
the time and the live births, and whether the data are monthly. Set it
once per session with
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md);
[`with_config()`](https://github.sacema.org/pviem/reference/config_pviem.md)
and
[`local_config()`](https://github.sacema.org/pviem/reference/config_pviem.md)
change it only temporarily.

- [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)
  [`get_pviem_config()`](https://github.sacema.org/pviem/reference/config_pviem.md)
  [`with_config()`](https://github.sacema.org/pviem/reference/config_pviem.md)
  [`local_config()`](https://github.sacema.org/pviem/reference/config_pviem.md)
  **\[experimental\]** : Configure column mappings

## Input preparation

Convert the vaccination schedule and the efficacy estimates to the
format used by the estimation, and build the inputs derived from your
data.

- [`preprocess_vs_info()`](https://github.sacema.org/pviem/reference/preprocess_vs_info.md)
  : Preprocess vaccination schedule
- [`preprocess_efficacy()`](https://github.sacema.org/pviem/reference/preprocess_efficacy.md)
  : Preprocess vaccine efficacy data
- [`get_neighbors()`](https://github.sacema.org/pviem/reference/get_neighbors.md)
  : Get all administrative units neighbors
- [`get_default_sample_pair()`](https://github.sacema.org/pviem/reference/get_default_sample_pair.md)
  : Get the default sample pair for ratio computation

## Input validation

Check every input before the estimation, one at a time or all at once.
Each validator returns `TRUE` invisibly or stops with an informative
error.

- [`validate_all_data()`](https://github.sacema.org/pviem/reference/validate_all_data.md)
  [`validate_vs_info()`](https://github.sacema.org/pviem/reference/validate_all_data.md)
  [`validate_efficacy()`](https://github.sacema.org/pviem/reference/validate_all_data.md)
  [`validate_ri_data()`](https://github.sacema.org/pviem/reference/validate_all_data.md)
  [`validate_birth_seasonality()`](https://github.sacema.org/pviem/reference/validate_all_data.md)
  [`validate_sample_pair()`](https://github.sacema.org/pviem/reference/validate_all_data.md)
  [`validate_vax_imm_type()`](https://github.sacema.org/pviem/reference/validate_all_data.md)
  : Validate data required by the package

## Estimation steps

The steps of the immunity estimation, in the order they are applied to
the routine immunization data. Use them to inspect or customise a step.

- [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md)
  : Missing doses imputation
- [`shift_doses()`](https://github.sacema.org/pviem/reference/shift_doses.md)
  [`compute_shift_prop()`](https://github.sacema.org/pviem/reference/shift_doses.md)
  : Shift doses to match birth cohort
- [`handle_extra_doses()`](https://github.sacema.org/pviem/reference/handle_extra_doses.md)
  : Handle extra doses
- [`compute_immunity()`](https://github.sacema.org/pviem/reference/compute_immunity.md)
  [`compute_immunity_by_type()`](https://github.sacema.org/pviem/reference/compute_immunity.md)
  : Estimate vaccine-derived immunity

## Full estimation

Run all the estimation steps in one call, for one or many stochastic
samples, and summarise the samples.

- [`compute_immunity_samples()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md)
  [`compute_immunity_sample()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md)
  [`summarize_immunity_samples()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md)
  : Estimate vaccine-induced immunity levels from routine immunization
  data

## Example data

Synthetic datasets for the fictional country Fakeland, used in the
examples and vignettes. They show the expected format of each input.

### Routine immunization and births

- [`dummy_yearly_ri_data`](https://github.sacema.org/pviem/reference/dummy_yearly_ri_data.md)
  : Yearly routine immunization (RI) dummy data
- [`dummy_monthly_ri_data`](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md)
  : Monthly routine immunization (RI) dummy data
- [`dummy_birth_seasonality`](https://github.sacema.org/pviem/reference/dummy_birth_seasonality.md)
  : Birth seasonality dummy data

### Vaccination schedule and efficacy

- [`dummy_vs_info`](https://github.sacema.org/pviem/reference/dummy_vs_info.md)
  : Vaccination schedule dummy table
- [`prep_dummy_vs_info`](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md)
  : Preprocessed vaccination schedule dummy table
- [`efficacy_default`](https://github.sacema.org/pviem/reference/efficacy_default.md)
  : Default vaccine efficacy estimates data
- [`prep_dummy_efficacy`](https://github.sacema.org/pviem/reference/prep_dummy_efficacy.md)
  : Preprocessed vaccine efficacy dummy data

### Administrative boundaries

- [`fakeland`](https://github.sacema.org/pviem/reference/fakeland.md) :
  Fake country shapefile for illustrations

## Deprecated

These functions and datasets are kept for backward compatibility and
will be removed in a future version.

- [`compute_doses_ratio()`](https://github.sacema.org/pviem/reference/compute_doses_ratio.md)
  **\[deprecated\]** : Compute doses ratio for imputation
- [`validate_live_births()`](https://github.sacema.org/pviem/reference/validate_live_births.md)
  **\[deprecated\]** : Validate live births data
- [`dummy_ri_data`](https://github.sacema.org/pviem/reference/dummy_ri_data.md)
  **\[deprecated\]** : Dummy routine immunization (RI) data
- [`dummy_live_births`](https://github.sacema.org/pviem/reference/dummy_live_births.md)
  **\[deprecated\]** : Dummy data for live births
- [`prep_efficacy_default`](https://github.sacema.org/pviem/reference/prep_efficacy_default.md)
  **\[deprecated\]** : Preprocessed vaccine efficacy dummy data
