# Estimate vaccine-derived immunity

- `compute_immunity()`: Estimate immunity based on handled extra-doses
  routine immunization data and dose-specific vaccine efficacy.

- `compute_immunity_by_type()`: Estimate immunity by immunity type based
  on computed immunity by `compute_immunity()` and immunity type
  conferred by each vaccine.

## Usage

``` r
compute_immunity(ri_data, efficacy, ..., dd_assumption = "organised")

compute_immunity_by_type(immunity_estimates, vax_imm_type = NULL, rho = 0)
```

## Arguments

- ri_data:

  `[data.frame]` Routine immunization data in the format required by
  [`impute_missing_doses()`](https://github.sacema.org/pviem/reference/impute_missing_doses.md).
  Missing values are permitted only in vaccine-dose columns.

- efficacy:

  `[data.frame]` Vaccine doses efficacy estimates table preprocessed
  with
  [`preprocess_efficacy()`](https://github.sacema.org/pviem/reference/preprocess_efficacy.md)
  which is structured as
  [prep_dummy_efficacy](https://github.sacema.org/pviem/reference/prep_dummy_efficacy.md).
  [efficacy_default](https://github.sacema.org/pviem/reference/efficacy_default.md)
  defines the structure of the raw format before preprocessing.

- ...:

  Forces optional arguments to be passed by name and allows for future
  extensions without breaking existing code. Must be empty.

- dd_assumption:

  `['organised' | 'random']` Indicates assumptions about dose receipt
  patterns when computing immunity (see **Dose receipt patterns
  assumptions** section in details).

- immunity_estimates:

  `[data.table]` The immunity estimates per vaccine.

- vax_imm_type:

  `[list<character>]` Named list mapping each vaccine to one or more
  immunity types (see **Vaccine immunity type mapping** in Details). For
  example, `list(OPV = c("mucosal", "humoral"), IPV = "humoral")`.

- rho:

  `[numeric(1) | matrix]` Controls the correlation between different
  vaccines when calculating immunity at the population level (see
  **Correlation between vaccines** section in details).

## Value

- `compute_immunity()`: `[data.table]` Immunity estimates by
  administrative unit, year, month (if applicable), serotype and
  vaccine. The columns are: administrative unit, year and month (if
  applicable) columns, defined in the `admin`, `year`, `month` (if
  `monthly = TRUE`) arguments of
  [`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)
  respectively, with `serotype`, `vaccine`, `immunity_level`,
  `zero_dose` and `live_births` columns. `immunity_level` is the
  immunity estimate calculated as the proportion of individuals who
  acquire immunity from a given vaccine while `zero_dose` is the
  proportion of individuals who did not receive any dose of a given
  vaccine in a birth cohort.

- `compute_immunity_by_type()`: `[data.table]` Immunity estimates by
  administrative unit, year, month (if applicable), serotype and
  immunity type. The columns are the same as for the previous function
  with `vaccine` column replaced by `type` column holding the immunity
  type. Here `immunity_level` is the proportion of individuals who get
  immunity of a given type.

## Details

### Dose receipt patterns assumptions

The assumptions about dose receipt patterns when computing immunity are
crucial for accurately estimating immunity levels in a population. The
`dd_assumption` parameter allows you to specify these assumptions, which
can significantly impact the resulting immunity estimates. Here are the
details of the two assumptions:

- `'organised'` (default): Ideally, the number of children receiving the
  *n*th dose of a vaccine in a given administrative unit-time should not
  exceed those who received the \*(n-1)\*th dose (or the birth cohort
  size for the first dose). However, real-world data often violates this
  logical constraint due to migration, mortality, or reporting
  discrepancies. The `'organised'` assumption enforces sequential
  consistency in dose receipt: no child receives dose *k* without all
  the preceding doses. For each administrative unit-time, the dose
  counts of a vaccine are sorted in decreasing order, and the number of
  children who received exactly *k* doses is the *k*th largest count
  minus the \*(k+1)\*th largest one (the smallest count is the number of
  children who received all the doses). For example, with counts of 100,
  80 and 90 for three doses, 10 children received exactly one dose
  (100 - 90), 10 exactly two (90 - 80) and 80 all three. The rest of the
  birth cohort received no dose (`zero_dose`).

- `'random'`: Represents a bounding case with extreme assumptions: dose
  numbers are recorded based solely on the child's age, independent of
  vaccination history. Under this scenario, receiving doses at older
  ages is uncorrelated with receiving doses at younger ages. The number
  of children with each number of doses is then **drawn at random** from
  a multinomial distribution, so results vary between runs: set a seed
  (e.g. with [`set.seed()`](https://rdrr.io/r/base/Random.html) or
  [`withr::with_seed()`](https://withr.r-lib.org/reference/with_seed.html))
  for reproducible results.

In both cases, the numbers of children by number of doses are combined
with the n-doses efficacy estimates to calculate immunity levels.

### Vaccine immunity type mapping

The `vax_imm_type` argument allows you to specify which immunity types
each vaccine confers. This should be a named list where:

- **Keys**: Vaccine names (e.g., "OPV", "IPV")

- **Values**: Character vectors of immunity types (e.g.,
  `c("mucosal", "humoral")`)

If you are working exclusively with Polio's OPV and/or IPV vaccines
named exactly as such in the vaccination schedules table (see
[dummy_vs_info](https://github.sacema.org/pviem/reference/dummy_vs_info.md)),
you can omit this argument. The function defaults to:
`list(OPV = c("mucosal", "humoral"), IPV = "humoral")` which covers the
standard Polio vaccination scenario.

The function accommodates any number of immunity types and vaccine
combinations, provided that (1) the immunity types are specified in
`vax_imm_type`, and (2) the corresponding vaccine doses appear in both
your routine immunization and efficacy estimates data.

### Correlation between vaccines

The `rho` parameter, between 0 and 1, sets the correlation between
vaccines that contribute to the same immunity type. For two vaccines A
and B with immunity levels \\p_A\\ and \\p_B\\, the proportion immune
through both is \$\$P(A \cap B) = p_A p_B + \rho \sqrt{p_A (1 - p_A) p_B
(1 - p_B)},\$\$ bounded to its possible range, and the immunity level of
the type is \\p_A + p_B - P(A \cap B)\\.

- `rho = 0`: Receiving one vaccine is unrelated to receiving the other
  (largest combined immunity).

- `rho = 1`: Children who receive one vaccine are as likely as the data
  allow to also receive the other, so the two vaccines overlap most
  (smallest combined immunity).

- `0 < rho < 1`: Partial overlap between the two.

If more than two vaccines contribute to the same immunity type, the same
formula is applied to every subset of vaccines (inclusion-exclusion),
and `rho` can be:

- a single value applied uniformly across all vaccine pairs, or

- a correlation matrix specifying pairwise correlations between each
  vaccine. The matrix rows and columns should be named according to the
  vaccine names in `vax_imm_type`.

## Note

Ideally, `ri_data` should be the output of
[`handle_extra_doses()`](https://github.sacema.org/pviem/reference/handle_extra_doses.md)
to make sure that no dose count exceed the birth cohort.

## See also

[`handle_extra_doses()`](https://github.sacema.org/pviem/reference/handle_extra_doses.md),
[`compute_immunity_samples()`](https://github.sacema.org/pviem/reference/compute_immunity_sample.md),
[`preprocess_efficacy()`](https://github.sacema.org/pviem/reference/preprocess_efficacy.md),
[`validate_ri_data()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`validate_vax_imm_type()`](https://github.sacema.org/pviem/reference/validate_all_data.md),
[`config_pviem()`](https://github.sacema.org/pviem/reference/config_pviem.md)

## Examples

``` r
# Map the administrative columns of the bundled datasets
config_pviem(admin = c("prov_code", "dist_code"))
admin_cols <- c("admin1_code", "admin2_code")
neighbors <- get_neighbors(fakeland, admin_cols = admin_cols)
ri_data <- withr::with_seed(42, {
  dummy_yearly_ri_data |>
    impute_missing_doses() |>
    shift_doses(
      vs_info = prep_dummy_vs_info,
      birth_seasonality = dummy_birth_seasonality
    ) |>
    handle_extra_doses(neighbors = neighbors)
})

# Immunity by vaccine and serotype
immunity <- compute_immunity(ri_data, prep_dummy_efficacy)
head(immunity)
#>    prov_code dist_code  year serotype vaccine immunity_level  zero_dose
#>       <char>    <char> <int>   <char>  <char>          <num>      <num>
#> 1:      PR_E       E02  2019      PV1     IPV      0.5531595 0.05192744
#> 2:      PR_E       E04  2018      PV1     IPV      0.5996592 0.00000000
#> 3:      PR_F       F01  2020      PV1     IPV      0.4281757 0.13798134
#> 4:      PR_E       E01  2014      PV1     IPV      0.5502974 0.07088135
#> 5:      PR_B       B02  2014      PV1     IPV      0.5653813 0.00000000
#> 6:      PR_E       E02  2018      PV1     IPV      0.5784745 0.02360194
#>    live_births
#>          <num>
#> 1:       39690
#> 2:       42541
#> 3:       36331
#> 4:       59522
#> 5:       36086
#> 6:       38768

# Assume doses are received independently of earlier ones (random draws)
immunity_random <- withr::with_seed(42, {
  compute_immunity(ri_data, prep_dummy_efficacy, dd_assumption = "random")
})
head(immunity_random)
#>    prov_code dist_code  year serotype vaccine immunity_level   zero_dose
#>       <char>    <char> <int>   <char>  <char>          <num>       <num>
#> 1:      PR_E       E02  2019      PV1     IPV      0.5575901 0.005668934
#> 2:      PR_E       E04  2018      PV1     IPV      0.5996298 0.000000000
#> 3:      PR_F       F01  2020      PV1     IPV      0.4347761 0.068674135
#> 4:      PR_E       E01  2014      PV1     IPV      0.5565665 0.007728235
#> 5:      PR_B       B02  2014      PV1     IPV      0.5639472 0.000000000
#> 6:      PR_E       E02  2018      PV1     IPV      0.5804671 0.001031779
#>    live_births
#>          <num>
#> 1:       39690
#> 2:       42541
#> 3:       36331
#> 4:       59522
#> 5:       36086
#> 6:       38768

# Immunity by type: OPV confers mucosal and humoral immunity, IPV only humoral
vax_imm_type <- list(OPV = c("mucosal", "humoral"), IPV = "humoral")
head(compute_immunity_by_type(immunity, vax_imm_type))
#>    prov_code dist_code  year serotype    type immunity_level live_births
#>       <char>    <char> <int>   <char>  <char>          <num>       <num>
#> 1:      PR_E       E02  2019      PV1 humoral      0.8925799       39690
#> 2:      PR_E       E04  2018      PV1 humoral      0.9385281       42541
#> 3:      PR_F       F01  2020      PV1 humoral      0.8670189       36331
#> 4:      PR_E       E01  2014      PV1 humoral      0.8043881       59522
#> 5:      PR_B       B02  2014      PV1 humoral      0.8142688       36086
#> 6:      PR_E       E02  2018      PV1 humoral      0.9422932       38768

# Assume OPV and IPV uptake are perfectly correlated
head(compute_immunity_by_type(immunity, vax_imm_type, rho = 1))
#>    prov_code dist_code  year serotype    type immunity_level live_births
#>       <char>    <char> <int>   <char>  <char>          <num>       <num>
#> 1:      PR_E       E02  2019      PV1 humoral      0.7596008       39690
#> 2:      PR_E       E04  2018      PV1 humoral      0.8464512       42541
#> 3:      PR_F       F01  2020      PV1 humoral      0.7674441       36331
#> 4:      PR_E       E01  2014      PV1 humoral      0.5650194       59522
#> 5:      PR_B       B02  2014      PV1 humoral      0.5726572       36086
#> 6:      PR_E       E02  2018      PV1 humoral      0.8631000       38768
```
