# Estimate vaccine-induced immunity levels from routine immunization data

- `compute_immunity_sample()`: Wrapper that estimates immunity for a
  single imputation sample from imputation through immunity estimation.

- `compute_immunity_samples()`: Performs the complete process for
  multiple imputation samples. The number of samples depends on your
  chosen `imputation_mode`:

  - `'deterministic'`: Fixed at 3 samples (minimum, mean, and maximum
    aggregations);

  - `'stochastic'`: User-specified via the `n_samples` argument;

  - `'custom'`: Specify `n_samples` if your custom function is
    stochastic; otherwise, all samples will yield identical results.

- `summarize_immunity_samples()`: Aggregates immunity estimates across
  multiple samples (output of `compute_immunity_samples()`) by computing
  the mean, standard deviation, median, empirical 2.5% and 97.5%
  quantiles, and t-based 95% confidence limits for the mean.

## Usage

``` r
compute_immunity_samples(
  ri_data,
  live_births = deprecated(),
  vs_info,
  efficacy,
  neighbors,
  ...,
  n_samples = 1,
  birth_seasonality = NULL,
  sample_pair = NULL,
  imputation_mode = NULL,
  sample_mode = NULL,
  bandwidth = 1,
  zero.rm = TRUE,
  .sampler_args = rlang::list2(),
  shift_mode = "full",
  hed_assumption = NULL,
  max_level = 1,
  dd_assumption = NULL,
  vax_imm_type = NULL,
  rho = 0,
  per_imm_type = TRUE,
  quiet = TRUE,
  seed = TRUE
)

compute_immunity_sample(
  ri_data,
  efficacy,
  neighbors,
  ...,
  doses_ratio = deprecated(),
  vs_info = NULL,
  birth_seasonality = NULL,
  shift_prop = NULL,
  sample_pair = NULL,
  imputation_mode = NULL,
  sample_mode = NULL,
  bandwidth = 1,
  zero.rm = TRUE,
  .sampler_args = rlang::list2(),
  shift_mode = "full",
  hed_assumption = NULL,
  max_level = 1,
  dd_assumption = NULL,
  vax_imm_type = NULL,
  rho = 0,
  per_imm_type = TRUE,
  quiet = TRUE
)

summarize_immunity_samples(
  immunity_samples,
  ...,
  by_admin = NULL,
  by_time = NULL
)
```

## Arguments

- ri_data:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

- live_births:

  `[data.frame]` **\[deprecated\]** Number of babies born in a given
  admin unit in a given year. This argument is deprecated as of version
  0.2.0. Please include the live births data in the routine immunization
  data (`ri_data`) instead with its column named according to `birth`
  argument in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).

- vs_info:

  `[data.frame]` The vaccination schedule table preprocessed with
  [`preprocess_vs_info()`](https://github.sacema.org/pviem/reference/preprocess_vs_info.md)
  which is structured as
  [prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md).
  [dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md)
  defines the structure of the raw format before preprocessing.

- efficacy:

  `[data.frame]` Vaccine doses efficacy estimates table preprocessed
  with
  [`preprocess_efficacy()`](https://github.sacema.org/pviem/reference/preprocess_efficacy.md)
  which is structured as
  [prep_dummy_efficacy](https://github.sacema.org/pviem/reference/prep_dummy_efficacy.md).
  [efficacy_default](https://github.sacema.org/pviem/reference/efficacy_default.md)
  defines the structure of the raw format before preprocessing.

- neighbors:

  As defined in
  [`handle_extra_doses()`](https://github.sacema.org/pviem/reference/handle_extra_doses.md).

- ...:

  Forces optional arguments to be passed by name and allows for future
  extensions without breaking existing code. Must be empty.

- n_samples:

  `[integer(1)]` The number of samples to compute. The default is 1.
  This argument is used only for `imputation_mode = "stochastic"` and
  `imputation_mode = "custom"`. Deterministic mode ignores it and always
  returns the package's fixed minimum, mean, and maximum samples.

- birth_seasonality:

  As defined in
  [`shift_doses()`](https://github.sacema.org/pviem/reference/shift_doses.md).

- sample_pair:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

- imputation_mode:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

- sample_mode:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

- bandwidth:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

- zero.rm:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

- .sampler_args:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

- shift_mode:

  As defined in
  [`shift_doses()`](https://github.sacema.org/pviem/reference/shift_doses.md).

- hed_assumption:

  As defined in
  [`handle_extra_doses()`](https://github.sacema.org/pviem/reference/handle_extra_doses.md).

- max_level:

  As defined in
  [`handle_extra_doses()`](https://github.sacema.org/pviem/reference/handle_extra_doses.md).

- dd_assumption:

  As defined in
  [`compute_immunity()`](https://github.sacema.org/pviem/reference/compute_immunity.md).

- vax_imm_type:

  As defined in
  [`compute_immunity_by_type()`](https://github.sacema.org/pviem/reference/compute_immunity.md).

- rho:

  As defined in
  [`compute_immunity_by_type()`](https://github.sacema.org/pviem/reference/compute_immunity.md).

- per_imm_type:

  `[logical(1)]` If TRUE (default), computes immunity per immunity type.
  If FALSE, computes immunity per vaccine.

- quiet:

  As defined in
  [`handle_extra_doses()`](https://github.sacema.org/pviem/reference/handle_extra_doses.md).

- seed:

  `[numeric(1)]` A seed for reproducibility as described in
  [`furrr::furrr_options()`](https://furrr.futureverse.org/reference/furrr_options.html).

- doses_ratio:

  `[data.frame]` **\[deprecated\]** This argument is deprecated as of
  version 0.2.0 and will be removed in future versions. Ratios are now
  computed internally within the imputation functions
  ([`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md)),
  so there is no need to compute them separately and pass them as an
  argument.

- shift_prop:

  As defined in
  [`shift_doses()`](https://github.sacema.org/pviem/reference/shift_doses.md).

- immunity_samples:

  `[data.frame]` Immunity estimates samples output from
  `compute_immunity_samples()`.

- by_admin:

  `[character]` Optional character vector of administrative columns to
  group by when summarizing immunity samples. When provided, it must be
  a subset of the administrative columns defined in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).
  By default, it groups by all administrative columns defined in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).

- by_time:

  `[character]` Optional character vector of time columns to group by
  when summarizing immunity samples. When provided, it must be a subset
  of year and month (if applicable) columns defined in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).
  By default, it groups by all time columns defined in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).

## Value

- `compute_immunity_sample()`: `[data.table]` A single immunity-estimate
  sample, as returned by
  [`compute_immunity_by_type()`](https://github.sacema.org/pviem/reference/compute_immunity.md)
  when `per_imm_type = TRUE`, or
  [`compute_immunity()`](https://github.sacema.org/pviem/reference/compute_immunity.md)
  otherwise.

- `compute_immunity_samples()`: `[data.table]` Multiple samples of the
  previous function, each identified by the `sample` column.

- `summarize_immunity_samples()`: `[data.table]` Summary statistics
  grouped by the requested administrative and time columns, `serotype`,
  and either `type` or `vaccine`. Statistic columns are `.mean`, `.sd`,
  `.median`, `.lower` and `.upper` (the empirical 2.5% and 97.5%
  quantiles), and `.ci95l` and `.ci95u` (t-based 95% confidence limits
  for the mean). Quantiles describe the sample distribution; the
  confidence limits describe uncertainty in its mean.

## Note

When `furrr` package is installed and `plan(multisession)` or friends is
set, the `compute_immunity_samples()` will compute the samples in
parallel. This makes the computation faster.

Both `by_admin` and `by_time` arguments can be used together to specify
the grouping variables for summarizing immunity samples. If neither is
provided, the function will summarize by all administrative and time
columns defined in
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).

## See also

[`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md),
[`shift_doses()`](https://github.sacema.org/pviem/reference/shift_doses.md),
[`handle_extra_doses()`](https://github.sacema.org/pviem/reference/handle_extra_doses.md),
[`compute_immunity()`](https://github.sacema.org/pviem/reference/compute_immunity.md),
[`compute_immunity_by_type()`](https://github.sacema.org/pviem/reference/compute_immunity.md),
[`compute_shift_prop()`](https://github.sacema.org/pviem/reference/shift_doses.md),
[`get_neighbors()`](https://github.sacema.org/pviem/reference/get_neighbors.md),
[`get_default_sample_pair()`](https://github.sacema.org/pviem/reference/get_default_sample_pair.md),
[`validate_all_data()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`preprocess_efficacy()`](https://github.sacema.org/pviem/reference/preprocess_efficacy.md),
[`preprocess_vs_info()`](https://github.sacema.org/pviem/reference/preprocess_vs_info.md),
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)

## Examples

``` r
# Map the administrative columns of the bundled datasets
config_pviem(admin = c("prov_code", "dist_code"))
admin_cols <- c("admin1_code", "admin2_code")
neighbors <- get_neighbors(fakeland, admin_cols = admin_cols)

# A single immunity sample, from imputation to immunity by type
immunity <- withr::with_seed(42, {
  compute_immunity_sample(
    ri_data = dummy_yearly_ri_data,
    efficacy = prep_dummy_efficacy,
    neighbors = neighbors,
    vs_info = prep_dummy_vs_info,
    birth_seasonality = dummy_birth_seasonality
  )
})
head(immunity)
#>    prov_code dist_code  year serotype    type immunity_level live_births
#>       <char>    <char> <int>   <char>  <char>          <num>       <num>
#> 1:      PR_E       E02  2019      PV1 humoral      0.8925799       39690
#> 2:      PR_E       E04  2018      PV1 humoral      0.9385281       42541
#> 3:      PR_F       F01  2020      PV1 humoral      0.8670189       36331
#> 4:      PR_E       E01  2014      PV1 humoral      0.8043881       59522
#> 5:      PR_B       B02  2014      PV1 humoral      0.8142688       36086
#> 6:      PR_E       E02  2018      PV1 humoral      0.9422932       38768

# Several samples, after validating all the inputs
immunity_samples <- withr::with_seed(42, {
  compute_immunity_samples(
    ri_data = dummy_yearly_ri_data,
    vs_info = prep_dummy_vs_info,
    efficacy = prep_dummy_efficacy,
    neighbors = neighbors,
    n_samples = 3,
    birth_seasonality = dummy_birth_seasonality
  )
})
table(immunity_samples$sample)
#> 
#>    1    2    3 
#> 1560 1560 1560 

# Summary statistics across samples, by district and year ...
head(summarize_immunity_samples(immunity_samples))
#>    prov_code dist_code  year serotype    type     .mean          .sd   .median
#>       <char>    <char> <int>   <char>  <char>     <num>        <num>     <num>
#> 1:      PR_F       F04  2014      PV1 humoral 0.8133699 0.0082540266 0.8160245
#> 2:      PR_B       B05  2020      PV1 humoral 0.9005363 0.0000000000 0.9005363
#> 3:      PR_C       C04  2010      PV1 humoral 0.8289719 0.0002286451 0.8289778
#> 4:      PR_C       C05  2020      PV1 humoral 0.8600957 0.0041424532 0.8579332
#> 5:      PR_F       F02  2020      PV1 humoral 0.8784038 0.0034012123 0.8797217
#> 6:      PR_D       D01  2012      PV1 humoral 0.8115906 0.0073553784 0.8145388
#>       .lower    .upper    .ci95l    .ci95u
#>        <num>     <num>     <num>     <num>
#> 1: 0.8047107 0.8197728 0.7928658 0.8338741
#> 2: 0.9005363 0.9005363 0.9005363 0.9005363
#> 3: 0.8287522 0.8291865 0.8284039 0.8295399
#> 4: 0.8575045 0.8645249 0.8498052 0.8703861
#> 5: 0.8747999 0.8808875 0.8699547 0.8868529
#> 6: 0.8037845 0.8168908 0.7933189 0.8298624
# ... or by province and year
head(summarize_immunity_samples(immunity_samples, by_admin = "prov_code"))
#>    prov_code  year serotype    type     .mean         .sd   .median    .lower
#>       <char> <int>   <char>  <char>     <num>       <num>     <num>     <num>
#> 1:      PR_F  2014      PV1 humoral 0.8063121 0.034082637 0.8213293 0.7506117
#> 2:      PR_B  2020      PV1 humoral 0.8680007 0.023512793 0.8621310 0.8410524
#> 3:      PR_C  2010      PV1 humoral 0.8217331 0.012025834 0.8284231 0.8014496
#> 4:      PR_C  2020      PV1 humoral 0.8682749 0.026799505 0.8723627 0.8140721
#> 5:      PR_F  2020      PV1 humoral 0.8684334 0.008414901 0.8693607 0.8566085
#> 6:      PR_D  2012      PV1 humoral 0.8223328 0.013428545 0.8213209 0.8031920
#>       .upper    .ci95l    .ci95u
#>        <num>     <num>     <num>
#> 1: 0.8383699 0.7846571 0.8279672
#> 2: 0.9005363 0.8563081 0.8796934
#> 3: 0.8356958 0.8162590 0.8272072
#> 4: 0.9036564 0.8560759 0.8804739
#> 5: 0.8806114 0.8630869 0.8737800
#> 6: 0.8454610 0.8170207 0.8276450
```
