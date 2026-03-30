#' @param dist_codes `[character]` Character vector of district codes.
#' @param ri_data `[data.frame]` Data frame containing Routine immunization data as defined in [dummy_ri_data].
#' Except for [impute_missing_doses()], [compute_doses_ratio()], [compute_immunity_sample()] and [compute_immunity_samples()]
#' functions, this data:
#'  * should contain 'live_births' column and
#'  * shouldn't contain any missing values.
#' @param doses_ratio `[data.frame]` `r lifecycle::badge("deprecated")` Data frame containing the ratios for the missing doese
#' imputation. The columns are the same as in `ri_data` with the addition of `live_births` column. It is typically the output
#' of [compute_doses_ratio()]. This argument is deprecated. Need now to include the live births data in the `ri_data` instead
#' with its column named according to `birth` argument in [setup_pviem()].
#' @param vs_info `[data.frame]` Data frame containing the vaccination schedule information as the return value
#' of [preprocess_vs_info()].
#' @param efficacy `[data.frame]` Data frame containing vaccine efficacy as the return value of [preprocess_efficacy()].
#' @param live_births `[data.frame]` `r lifecycle::badge("deprecated")` Data frame containing the number of babies born
#' in a given admin unit in a given year. This argument is deprecated. Please include the live births data in the `ri_data`
#' instead with its column named according to `birth` argument in [setup_pviem()].
#' as defined in [dummy_live_births] data.
#' @param birth_seasonality `[data.frame]` Data frame containing the distribution of births across the 12 months of a year
#' for each district as defined in [dummy_birth_seasonality] data. If `NULL`, a uniform distribution is assumed, meaning that
#' the live births are uniformly distributed across the 12 months.
#' @param shift_prop `[data.frame]` Data frame containing the shift proportions for each vaccine and dose in each
#' district as the return value of [compute_shift_prop()].
#' @param neighbors `[list<character(1) = list<character>>]` Named list specifying neighbors of each district by level as the
#' return value of [get_neighbors()].
#' @param sample_pair `[list<character(1) = character(1)>]` Named list where each name is a dose we would like to impute
#' and the corresponding value is the dose we would like to use as denominator to compute the ratio used for missing dose
#' imputation. The reference dose may represent live births or any other dose.
#' @param doses_pair `[list<character(1) = character(1)>]` Named list where each name is a focus dose and the corresponding
#' value is the reference dose that should not be exceeded. The reference dose may represent live births or a prior dose.
#' @param imputation_mode `['stochastic'|'deterministic'|'custom']` Indicates the imputation mode.
#'  * `'stochastic'` (default): Impute missing values using the bootstrapping approach.
#'  * `'deterministic'`: Impute missing values using the mean, the minimum and the maximum ratios.
#'  * `'custom'`: Impute missing values using a custom sampling function.
#' @param sample_mode `[character(1) | function(1)]` A string indicating the sampling mode. The options
#' to choose from, depend on the `imputation_mode` value.
#'
#' * For `imputation_mode = stochastic`, options are:
#'   - `'uniform'` (default for this imputation mode): Assumes equal probability of sampling from any non-missing year within
#'   a district. All observed years are treated identically regardless of their temporal distance from the missing value.
#'   - `'position'`: Assigns higher sampling probability to non-missing values that are temporally closer to the missing year.
#'   Observations near the gap receive more weight.
#'   - `'gaussian'`: Similar to `'position'` but applies a Gaussian-shaped weighting function, providing a smooth decay in
#'   probability as temporal distance increases.
#'
#' * For `imputation_mode = deterministic`, options are:
#'   - `'mean'` (default for this imputation mode): Impute missing values using the mean of all non-null ratios for each missing value.
#'   - `'min'`: Impute missing values using the minimum of all non-null ratios for each missing value.
#'   - `'max'`: Impute missing values using the maximum of all non-null ratios for each missing value.
#'
#' * For `imputation_mode = custom`, `sample_mode` should be a function like `fun(r, na_idx, notnull_idx, ...)` where:
#'   - `r`: is a numeric vector of ratios.
#'   - `na_idx`: is an integer vector of indices of missing values in `r`.
#'   - `notnull_idx`: is an integer vector of indices of non-missing and non-zero (if `zero.rm` is `TRUE`) values in `r`.
#'   - `...`: additional arguments passed to the function.
#'
#' Note that the imputation is done by district and vaccine dose.
#'
#' @param bandwidth `[numeric(1)]` Indicates the bandwidth to use when `sample_mode` is "gaussian". The value has to be chosen carefully.
#'  * Small bandwidth (0.5-1): Very local imputation
#'  * Medium bandwidth (1-2): Balanced imputation
#'  * Large bandwidth (2+): Approaches simple bootstrap (when `sample_mode` is 'uniform')
#' @param zero.rm `[logical(1)]` If TRUE (default), zeros are removed when sampling during the imputation of missing doses.
#' @param ... Force optional arguments to be passed by name.
#' @param shift_mode `['full' | 'partial']` A character string indicating the shift mode.
#'  * `'full'` (default): Shift doses using the full proportion. This means that if the proportion is 0.5, half of the doses
#'  in a given year will be shifted to the previous year. However, if the proportion is 1.25, quarter of the doses
#'  in a given year will be shifted to the year before the previous year.
#'  * `'partial'`: Shift doses using the integer part of the proportion. This means that if the proportion is 0.5,
#'  nothing happens. In the other hand, if the proportion is 1.25, the number of doses in a given year will be
#'  moved to the previous year. So the difference with the "full" mode is that nothing/everything is shifted.
#' @param hed_assumption `['redistribute' | 'discard' | 'scale']` Indicates the assumption to use to deal with extra doses.
#' Options are:
#'  * `'redistribute'` (default): Extra doses are redistributed proportionally (based on the numberof unvaccinated children)
#'  to neighboring districts
#'  * `'discard'`: Extra doses are discarded if they exceed the reference dose.
#'  * `'scale'`: The number of live births is increased to match the number of available doses, assuming that the reported
#'    doses are accurate and live birth data may be underestimated.
#' @param dd_assumption `['organised' | 'random']` Indicates assumptions about dose receipt patterns when computing immunity.
#'  * `'organised'` (default): Ideally, the number of children receiving the *n*th dose of a vaccine in a given district-year
#'  should not exceed those who received the *(n-1)*th dose (or the birth cohort size for first doses). However,
#'  real-world data often violates this logical constraint due to migration, mortality, or reporting inconsistencies.
#'
#'  The `'organised'` assumption enforces sequential consistency in dose receipt. The algorithm works as follows:
#'
#'  1. For each district-year, identify the dose with the smallest count across the vaccine series (doses 1 through *n*)
#'  2. This minimum count represents the number of children who received **all** *n* doses
#'  3. Remove this dose count from the list an substract *n*-doses count from each of the remaining count
#'  4. The minimum count from the new list represents the number of children who received *n-1* doses
#'  4. Repeat this process iteratively for *n-2*, *n-3*, down to 0 dose.
#'
#'  This process ensures no child is counted as receiving dose *k* without having received all preceding doses. The resulting
#'  dose-specific populations are then combined with dose-specific efficacy estimates to calculate immunity levels by district,
#'  year, serotype, and vaccine.
#'
#'  * `'random'`: Represents a bounding case with extreme assumptions: dose numbers are recorded based solely on the child's
#'  age, independent of vaccination history. Under this scenario, receiving doses at older ages is uncorrelated with
#'  receiving doses at younger ages.
#'
#' @param max_level `[numeric(1)]` Controls how far extra doses can be redistributed, specifying the maximum neighbor
#' distance (in levels of adjacency) to consider.
#' @param vax_imm_type `[character(1) = vector]` Specifies which immunity types each vaccine confers. This should be a named
#' list where:
#'  * **Keys**: Vaccine names (e.g., "OPV", "IPV"
#'  * **Values**: Character vectors of immunity types (e.g., `c("mucosal", "humoral")`)
#'
#' If you are working exclusively with OPV and IPV, you can omit this argument. The function defaults to:
#' `list(OPV = c("mucosal", "humoral"), IPV = "humoral")`.
#'
#' The function accommodates any number of immunity types and vaccine combinations, provided that (1) the immunity types are
#' specified in `vax_imm_type`, and (2) the corresponding vaccine doses appear in both your routine immunization and
#' efficacy estimates data.
#'
#' @param rho `[numeric(1) | matrix]` Controls the correlation between different vaccines when calculating immunity
#' at the population level. This parameter is crucial when multiple vaccines contribute to the same immunity type:
#'  * `rho = 0`: Assumes independence between vaccines (no correlation), meaning that taking one vaccine does not tell
#'  you anything about taking another.
#'  * `rho = 1`: Assumes perfect correlation (dependence), meaning that if a child receives one vaccine, they are
#'  guaranteed to receive the other.
#'  * `0 < rho < 1`: Assumes partial correlation, indicating some level of association between vaccine uptake.
#'
#' If more than two vaccines contribute to the same immunity type, `rho` can be:
#'  * a single value applied uniformly across all vaccine pairs, or
#'  * a correlation matrix specifying pairwise correlations between each vaccine.
#'
#' This parameter reflects assumptions about whether individuals who receive and respond to one vaccine are
#' more or less likely to receive and respond to another vaccine that confers the same immunity type.
#'
#' @param per_imm_type `[logical(1)]` If TRUE (default), computes immunity per immunity type. If FALSE (default), computes
#' per vaccine immunity.
#' @param quiet `[logical(1)]` If TRUE (default), suppresses warnings during the redistribution process.
#' @param .sampler_args `[list]` A list of additional arguments to pass to the custom sampling function when
#' `imputation_mode` is "custom". This allows users to provide extra parameters required by their custom
#' sampling function without modifying the main function signature. These arguments will be passed as
#' named arguments to the custom sampling function.
#'
#' @name commonParams
NULL
