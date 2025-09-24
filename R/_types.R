#' @param dist_codes A character vector of district unique identifiers (codes).
#' @param dose_names A character vector of dose names.
#' @param doses_data A data frame containing Routine immunization data doses as defined in [dummy_ri]. Except for [impute_missing_doses()],
#' [compute_doses_ratio()], [compute_immunity_sample()] and [compute_immunity_samples()] functions, this data:
#'  * should contain 'live_births' column and
#'  * shouldn't contain any missing values.
#' @param known_doses A data frame containing RI known doses as defined in [dummy_ri] data.
#' @param doses_ratio A data frame containing the ratios for bootstrapping. The columns are the same as in `known_doses` with the addition
#'  of `live_births` column. It is typically the output of [compute_doses_ratio()].
#' @param vs_info A data frame containing the vaccination schedule information as the return value of [preprocess_vs()].
#' @param efficacy A data frame containing vaccine efficacy as the return value of [preprocess_efficacy()].
#' @param live_births A data frame containing the number of babies born in a given district in a given year as defined in [dummy_births] data.
#' @param birth_distro `r lifecycle::badge("deprecated")`  A data frame containing the distribution of births across the 12 months
#' of a year for each district as defined in [dummy_birth_distro] data. If `NULL`, a uniform distribution is assumed, meaning that
#' the live births are uniformly distributed across the 12 months.
#' @param birth_seasonality A data frame containing the distribution of births across the 12 months of a year for each district
#' as defined in [dummy_birth_seasonality] data. If `NULL`, a uniform distribution is assumed, meaning that the live births are
#' uniformly distributed across the 12 months.
#' @param shift_prop A data frame containing the shift proportions for each vaccine and dose in each district as the return value of
#' [compute_shift_prop()].
#' @param neighbors A list specifying neighbors of each district by level as the return value of [get_neighbors()].
#' @param sample_pair A named list where each name is a dose we would like to bootstrap and the corresponding value is the dose
#'  we would like to use as denominator to compute the ratio used for bootstrapping. The reference dose may represent live births
#'  or any other dose.
#' @param doses_pair A named list where each name is a focus dose and the corresponding value is the reference dose that
#'  should not be exceeded. The reference dose may represent live births or a prior dose.
#' @param imputation_mode A character string indicating the imputation mode. Either:
#'  * "stochastic" (default): Impute missing values using the bootstrapping approach.
#'  * "deterministic": Impute missing values using the mean, the minimum and the maximum ratios.
#'  * "custom": Impute missing values using a custom sampling function.
#' @param sample_mode A character string indicating the sampling mode. The options to choose from, depend on the `imputation_mode` value.
#' If `imputation_mode = stochastic`, options are:
#'  * "uniform" (default for this imputation mode): Sample uniformly from all non-null ratios for each missing value. This options
#'  is equivalent to a simple bootstrap.
#'  * "position": Non-null ratios are weighted based on their distance (in time) to the missing ratios. The Closer a non-null ratio is
#'  to a missing one, the higher its wight will be and thus the higher its probability of being sampled.
#'  * "gaussian": Similar to "position" but the weights are computed using a Gaussian function.
#'
#' If `imputation_mode = deterministic`, options are:
#'  * "mean" (default for this imputation mode): Impute missing values using the mean of all non-null ratios for each missing value.
#'  * "min": Impute missing values using the minimum of all non-null ratios for each missing value.
#'  * "max": Impute missing values using the maximum of all non-null ratios for each missing value.
#'
#' If `imputation_mode = custom`, `sample_mode` should be a function like `fun(r, na_idx, notnull_idx, ...)` where:
#'  * `r`: is a numeric vector of ratios.
#'  * `na_idx`: is an integer vector of indices of missing values in `r`.
#'  * `notnull_idx`: is an integer vector of indices of non-missing and non-zero (if `zero.rm` is `TRUE`) values in `r`.
#'  * `...`: additional arguments passed to the function.
#'
#' Note that the imputation is done by district.
#' @param bandwidth A numeric value indicating the bandwidth to use when `sample_mode` is "gaussian". The value has to be chosen carefully.
#' * Small bandwidth (0.5-1): Very local imputation
#' * Medium bandwidth (1-2): Balanced imputation
#' * Large bandwidth (2+): Approaches simple bootstrap (when `sample_mode` is 'uniform')
#' @param zero.rm Logical; if TRUE (default), zeros are removed when sampling during the imputation of missing doses.
#' @param ... Additional arguments to the sampling function when `imputation_mode` is "custom".
#' @param shift_mode A character string indicating the shift mode.
#'  * "full" (default): Shift doses using the full proportion. This means that if the proportion is 0.5, half of the doses
#'  in a given year will be shifted to the previous year. However, if the proportion is 1.25, quarter of the doses
#'  in a given year will be shifted to the year before the previous year.
#'  * "partial": Shift doses using the integer part of the proportion. This means that if the proportion is 0.5,
#'  nothing happens. In the other hand, if the proportion is 1.25, the number of doses in a given year will be
#'  moved to the previous year. So the difference with the "full" mode is that nothing/everything is shifted.
#' @param hed_pair_ref A character specifying the reference (dose and/or live births) to be used to compute the extra doses.
#'  If "birth" (default), the reference is the live births for all doses. However, if "previous", the reference is the previous dose
#'  for each dose except for the first dose which does not have a previous dose. Its reference is the live births.
#' @param hed_assumption A string indicating the assumption to use to deal with extra doses. Options are:
#'  * "redistribute" (default): Extra doses are redistributed proportionally to neighboring districts.
#'  * "discard": Extra doses are discarded if they exceed the reference dose.
#'  * "scale": The number of live births is increased to match the number of available doses, assuming that the reported doses are accurate and
#'    live birth data may be underestimated.
#' @param dd_assumption A string indicating how to handle vaccine extra-doses based on the specification in `dose_pair`.
#'  Options are:
#'  * "organised" (default): TO BE DETAILED
#'  * "random": TO BE DETAILED
#' @param max_level The maximum neighborhood level to consider when redistributing doses.
#' @param vax_imm_type A list mapping vaccines to immunity types fro computing per type immunity. The names of the list are the
#' vaccine names (e.g., "OPV", "IPV") and the values are the immunity types (e.g., "mucosal", "humoral"). A vaccine can map to
#' multiple immunity types given as a vector of strings. The default is `list(OPV = c("mucosal", "humoral"), IPV = "humoral")`
#' which means that OPV induces both mucosal and humoral immunity while IPV induces only humoral immunity. This default value is
#' meant for poliovirus vaccines and should be changed when using it another disease or if other vaccines are considered.
#' @param rho A numeric value between 0 and 1 representing the correlation coefficient between different vaccines.
#' This is useful when an immunity type is induced by multiple vaccines.
#' @param per_imm_type Logical; if TRUE, computes immunity per immunity type. If FALSE (default), computes per vaccine immunity.
#' @param quiet Logical; if TRUE (default), suppresses warnings during the redistribution process.
#'
#' @name commonParams
NULL
