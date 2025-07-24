#' @param dist_codes A character vector of district unique identifiers (codes).
#' @param known_doses A data frame containing RI known doses as defined in [dummy_ri] data.
#' @param doses_ratio A data frame containing the ratios for bootstrapping. The columns are the same as in `known_doses` with the addition
#'  of `live_births` column. It is typically the output of [compute_doses_ratio()].
#' @param vs_info A data frame containing the vaccination schedule information as the return value of [preprocess_vs()].
#' @param efficacy A data frame containing vaccine efficacy as the return value of [preprocess_efficacy()].
#' @param live_births A data frame containing the number of babies born in a given district in a given year as defined in [dummy_births] data.
#' @param birth_distro A data frame containing the distribution of births across the 12 months of a year for each district as defined in
#' [dummy_birth_distro] data
#' If `NULL`, a uniform distribution is assumed, meaning that the live births are uniformly distributed across the 12 months.
#' @param shift_prop_df A data frame containing the shift proportions for each vaccine and dose in each district as the return value of
#' [compute_shift_prop()].
#' @param neighbors A list specifying neighbors of each district by level as the return value of [get_neighbors()].
#' @param sample_pair A named list where each name is a dose we would like to bootstrap and the corresponding value is the dose
#'  we would like to use as denominator to compute the ratio used for bootstrapping. The reference dose may represent live births
#'  or any other dose.
#' @param doses_pair A named list where each name is a focus dose and the corresponding value is the reference dose that
#'  should not be exceeded. The reference dose may represent live births or a prior dose.
#' @param sample_mode A character string indicating the sampling mode. Either:
#'  * "uniform" (default): Sample uniformly from all non-null ratios for each missing value.
#'  * "normal": Sample normally from the ratios. The closest non-null ratios to a missing value will have the highest
#'  probability of being sampled.
#' @param shift_mode A character string indicating the shift mode.
#'  - "full" (default): Shift doses using the full proportion. This means that if the proportion is 0.5, half of the doses
#'  in a given year will be shifted to the previous year. However, if the proportion is 1.25, quarter of the doses
#'  in a given year will be shifted to the year before the previous year.
#'  - "partial": Shift doses using the integer part of the proportion. This means that if the proportion is 0.5,
#'  nothing happens. In the other hand, if the proportion is 1.25, the number of doses in a given year will be
#'  moved to the previous year. So the difference with the "full" mode is that nothing/everything is shifted.
#'  - "random": This is used when the proportion is not the same for all years for a given dose mainly due to
#'  some randomness which might have been introduced in the ratio.
#' @param hed_pair_ref A character specifying the reference (dose and/or live births) to be used to compute the extra doses.
#'  If "birth" (default), the reference is the live births for all doses. However, if "previous", the reference is the previous dose
#'  for each dose except for the first dose which does not have a previous dose. Its reference is the live births.
#' @param hed_assumption A string indicating the assumption to use to deal with extra doses. Options are:
#'  - "redistribute" (default): Extra doses are redistributed proportionally to neighboring districts.
#'  - "discard": Extra doses are discarded if they exceed the reference dose.
#'  - "scale": The number of live births is increased to match the number of available doses, assuming that the reported doses are accurate and
#'    live birth data may be underestimated.
#' @param dd_assumption A string indicating how to handle vaccine extra-doses based on the specification in `dose_pair`.
#'  Options are:
#'  - "organised" (default): TO BE DETAILED
#'  - "random": TO BE DETAILED
#' @param max_level The maximum neighborhood level to consider when redistributing doses.
#' @param quiet Logical; if TRUE (default), suppresses warnings during the redistribution process.
#'
#' @name commonParams
NULL

