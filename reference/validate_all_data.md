# Validate data required by the package

- `validate_all_data()`: Validate all data required by the package at
  once, and check that they are consistent with each other (e.g. the
  dose columns of `ri_data` must be doses of `vs_info`, and
  `sample_pair` must use columns of `ri_data`). It expects the
  vaccination schedule and efficacy tables preprocessed with
  [`preprocess_vs_info()`](https://github.sacema.org/pviem/reference/preprocess_vs_info.md)
  and
  [`preprocess_efficacy()`](https://github.sacema.org/pviem/reference/preprocess_efficacy.md).

&nbsp;

- `validate_vs_info()`: Validate vaccination schedule table.

&nbsp;

- `validate_efficacy()`: Validate efficacy data.

&nbsp;

- `validate_ri_data()`: Validate routine immunization data.

&nbsp;

- `validate_birth_seasonality()`: Validate birth seasonality data.

&nbsp;

- `validate_sample_pair()`: Validate sample pair.

&nbsp;

- `validate_vax_imm_type()`: Validate vaccine immunity type.

## Usage

``` r
validate_all_data(
  vs_info,
  efficacy,
  ri_data,
  live_births = deprecated(),
  ...,
  birth_seasonality = NULL,
  sample_pair = NULL,
  vax_imm_type = NULL
)

validate_vs_info(vs_info, ..., preprocessed = FALSE)

validate_efficacy(efficacy, vs_info, ..., preprocessed = FALSE)

validate_ri_data(ri_data, vs_info)

validate_birth_seasonality(birth_seasonality)

validate_sample_pair(sample_pair, ri_data)

validate_vax_imm_type(vax_imm_type, vs_info)
```

## Arguments

- vs_info:

  `[data.frame]` The vaccination schedule table. `validate_all_data()`
  and `validate_ri_data()` expect it preprocessed with
  [`preprocess_vs_info()`](https://github.sacema.org/pviem/reference/preprocess_vs_info.md)
  (as
  [prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md)).
  `validate_vs_info()` expects the raw table (as
  [dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md))
  unless `preprocessed = TRUE`. `validate_efficacy()` and
  `validate_vax_imm_type()` accept either.

- efficacy:

  `[data.frame]` Vaccine doses efficacy estimates table preprocessed
  with
  [`preprocess_efficacy()`](https://github.sacema.org/pviem/reference/preprocess_efficacy.md)
  which is structured as
  [prep_dummy_efficacy](https://github.sacema.org/pviem/reference/prep_dummy_efficacy.md).
  [efficacy_default](https://github.sacema.org/pviem/reference/efficacy_default.md)
  defines the structure of the raw format before preprocessing.

- ri_data:

  `[data.frame]` Routine immunization data in the format required by
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).
  Missing values are permitted only in vaccine-dose columns.

- live_births:

  `[data.frame]` **\[deprecated\]** Number of babies born in a given
  admin unit in a given year. This argument is deprecated as of version
  0.2.0. Please include the live births data in the routine immunization
  data (`ri_data`) instead with its column named according to `birth`
  argument in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).

- ...:

  Forces optional arguments to be passed by name and allows for future
  extensions without breaking existing code. Must be empty.

- birth_seasonality:

  As defined in
  [`shift_doses()`](https://github.sacema.org/pviem/reference/shift_doses.md).

- sample_pair:

  As defined in
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).

- vax_imm_type:

  As defined in
  [`compute_immunity_by_type()`](https://github.sacema.org/pviem/reference/compute_immunity.md).

- preprocessed:

  `[logical(1)]` Whether the table being validated (`vs_info` for
  `validate_vs_info()`, `efficacy` for `validate_efficacy()`) is
  preprocessed. Default `FALSE` (raw).

## Value

`[logical(1)]` Throws an error if the validation fails, with descriptive
messages or returns invisibly `TRUE`.

## Validation rules

### General rules

- All data frames must be of class `data.frame` (or a subclass like
  `data.table`) and not be empty.

- All required columns must be present and no additional columns are
  allowed.

- Columns must have the correct names and data types as specified in the
  respective data specifications.

- No duplicated rows are allowed.

Beyond these general rules, there are specific validation checks for
each type of data frame. We break them down by data type in the sections
below.

### Vaccination schedule table

- Must contain the columns specified in
  [dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md)
  if `preprocessed = FALSE` or
  [prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md)
  otherwise.

- Columns must conform to the rules specified in
  [dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md)
  or
  [prep_dummy_vs_info](https://github.sacema.org/pviem/reference/prep_dummy_vs_info.md),
  depending on the value of `preprocessed`.

### Efficacy estimates table

- Must contain the columns specified in
  [efficacy_default](https://github.sacema.org/pviem/reference/efficacy_default.md)
  if `preprocessed = FALSE` or
  [prep_dummy_efficacy](https://github.sacema.org/pviem/reference/prep_dummy_efficacy.md)
  otherwise.

- Columns must conform to the rules specified in
  [efficacy_default](https://github.sacema.org/pviem/reference/efficacy_default.md)
  or
  [prep_dummy_efficacy](https://github.sacema.org/pviem/reference/prep_dummy_efficacy.md),
  depending on the value of `preprocessed`.

### Routine immunization data

- Columns name and specifications must conform to the rules specified in
  [dummy_monthly_ri_data](https://github.sacema.org/pviem/reference/dummy_monthly_ri_data.md)
  or
  [dummy_yearly_ri_data](https://github.sacema.org/pviem/reference/dummy_yearly_ri_data.md)
  depending on whether the data is monthly or yearly, which is
  determined by the `monthly` argument in
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md).

### Birth seasonality data

- Columns name and specifications must conform to the rules specified in
  [dummy_birth_seasonality](https://github.sacema.org/pviem/reference/dummy_birth_seasonality.md).

### Sample pair

- Must be a named list without duplicate names.

- All the names in the list must be part of the dose column names in
  `ri_data`.

- All the values in the list must be part of the dose column names and
  birth column name in `ri_data`.

### Vaccine immunity type

- Must be a named list without duplicate names.

- All the names in the list must be part of the vaccine names in
  `vs_info$vaccine`.

## Examples

``` r
# Datasets without administrative columns do not depend on the configuration
# (each validator returns `TRUE` invisibly or throws an error)
validate_vs_info(dummy_vs_info)
validate_vs_info(prep_dummy_vs_info, preprocessed = TRUE)
validate_efficacy(efficacy_default, dummy_vs_info)
vax_imm_type <- list(OPV = c("mucosal", "humoral"), IPV = "humoral")
validate_vax_imm_type(vax_imm_type, prep_dummy_vs_info)

# Map the administrative columns of the bundled datasets
config_pviem(admin = c("prov_code", "dist_code"))
validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info)
validate_birth_seasonality(dummy_birth_seasonality)
validate_sample_pair(list(IPV2 = "live_births"), dummy_yearly_ri_data)

# Validate all the inputs at once
validate_all_data(
  vs_info = prep_dummy_vs_info,
  efficacy = prep_dummy_efficacy,
  ri_data = dummy_yearly_ri_data,
  birth_seasonality = dummy_birth_seasonality,
  sample_pair = get_default_sample_pair(dummy_yearly_ri_data),
  vax_imm_type = vax_imm_type
)

# Invalid inputs raise informative errors
ri_data <- dummy_yearly_ri_data
ri_data$OPV3 <- ri_data$OPV1 # OPV3 is not in the vaccination schedule
try(validate_ri_data(ri_data, prep_dummy_vs_info))
#> Error in validate_ri_data(ri_data, prep_dummy_vs_info) : 
#>   Invalid dose columns in 'ri_data'
#> • All dose columns must appear in the vaccination schedule ('vs_info') dose column. Dose columns in 'ri_data' not found in 'vs_info' are: 'OPV3'. Note that all column names ending with a digit are considered dose columns.
try(validate_sample_pair(list(IPV2 = "BCG1"), dummy_yearly_ri_data))
#> Error in validate_sample_pair(list(IPV2 = "BCG1"), dummy_yearly_ri_data) : 
#>   Bad sample pair
#> • sample_pair's name/value pairs should strictly be part of dose names in ri_data with the name 'live_births';
#>       unknown: 'BCG1'

# With a single administrative column, 'prov_code' becomes an unknown column
config_pviem(admin = "dist_code")
try(validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info))
#> Error in validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info) : 
#>   Missing and/or unknown column(s) in 'ri_data' data frame:
#> • column 'prov_code' is unknown
```
