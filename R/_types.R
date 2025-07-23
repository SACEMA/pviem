#' @param dist_codes A character vector of district unique identifiers (codes).
#' @param known_doses A data frame containing known doses. It should contain the columns `dist_code`, `year`, and the doses.
#'  Doses should be in the format `<vaccine><dose number>`, where `<vaccine>` is either "OPV" or "IPV" and `<dose number>` is an
#'  integer indicating the dose number.
#' @param doses_ratio A data frame containing the ratios for bootstrapping. The columns are the same as in `known_doses` with the addition
#'  of `live_births` column. It is typically the output of [compute_doses_ratio()].
#' @param vs_info A data frame containing the vaccination schedule information as the return value of [preprocess_vs()].
#' @param efficacy A data frame containing vaccine efficacy as the return value of [preprocess_efficacy()].
#' @param live_births A data frame containing the number of babies born in a given district in a given year. It should contain the columns
#'  `dist_code`, `year`, and `live_births`.
#' @param birth_distro A data frame containing the distribution of births across the 12 months of a year for each district.
#' It should sum to 1 (or very close to it) across all the months for each district and have the columns:
#'  #' - `dist_code`: Type character representing each district unique identifier (code).
#'  #' - `month`: Type integer representing the month (1 for January, 2 for February, ..., 12 for December).
#'  #' - `birth_prop`: Type numeric representing the proportion of births in each month.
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

#' Fake country shapefile
#'
#' A fake country shapefile for the package usage illustration purposes.
#'
#' @format A .geojson file containing a fake country shapefile with administrative 0, 1 and 2 boundaries.
#' @source Generated data
"fakeland"

#' Dummy data for live births
#'
#' A data frame containing dummy data for live births in a given district in a given year in `fakeland` country.
#' It also represents the format of the live births data that is expected by the package functions.
#'
#' @format A data frame with the following columns:
#' \describe{
#'   \item{dist_code}{Each district unique identifier (code). Should match the district codes in the shapefile.}
#'   \item{year}{Year the live births have been recorded.}
#'   \item{live_births}{Number of live births in a given district in a given year.}
#' }
#'
#' @source Generated data
#'
#' @aliases dummy_births dummy_birth_distro
#'
#' @name births_data
#' @docType data
'dummy_births'

#' Dummy data for live births
#'
#' A data frame containing dummy data for live births in a given district in a given year in `fakeland` country.
#' It also represents the format of the live births data that is expected by the package functions.
#'
#' @format A data frame with the following columns:
#' \describe{
#'   \item{dist_code}{Each district unique identifier (code). Should match the district codes in the shapefile.}
#'   \item{month}{Month number in a year (1 to 12)}
#'   \item{birth_prop}{The proportion of live births in each month. This should be a numeric value between 0 and 1,
#'   representing the proportion of live births in that month compared to the total number of live births in the year.
#'   It should sum to 1 for each district across all months.}
#' }
#'
#' @source Generated data
#'
#' @rdname births_data
'dummy_birth_distro'

#' Dummy data for vaccination schedule
#'
#' A data frame containing dummy data for vaccination schedule in `fakeland` country.
#' It also represents the format of the vaccination schedule data that is expected by the package functions.
#'
#' @format A data frame with the following columns:
#' \describe{
#'    \item{vaccine}{Vaccine name (i.e 'OPV').}
#'    \item{dose_num}{Dose number (i.e 1).}
#'    \item{age}{Age the dose is given (i.e 6).}
#'    \item{age_unit}{Unit of the age  ('week', 'month' or 'year').}
#' }
#'
#' @source Generated data
'dummy_vs'

#' Dummy data for Routine Immunization (RI)
#'
#' A data frame containing dummy data for Routine Immunization (RI) in `fakeland` country.
#' It also represents the format of the RI data that is expected by the package functions.
#'
#' @format A data frame with the following columns:
#' \describe{
#'    \item{dist_code}{Each district unique identifier (code).}
#'    \item{year}{Year the doses distributed have been recorded.}
#'    \item{OPV0, OPV1, IPV1, IPV2}{A set of columns representing the doses distributed in a given district in a given year.
#'    Each column name is in the format `<vaccine><dose number>`, where `<vaccine>` is either "OPV" or "IPV" other vaccine
#'    and `<dose number>` is an integer indicating the dose number as in `dummy_vs` data frame.}
#' }
#'
#' @source Generated data.
'dummy_ri'

#' Dummy data for vaccine efficacy
#'
#' A data frame containing dummy data for vaccine efficacy in `fakeland` country.
#' It also represents the format of the RI data that is expected by the package functions.
#'
#' @format A data frame with the following columns:
#' \describe{
#'    \item{type}{Whether the efficacy is per-dose or n-doses  ('per-dose' or 'n-dose').}
#'    \item{serotype}{Serotype of the vaccine written like  `PV<n>`, where `<n>` is an integer indicating the serotype number.
#'    Might be 1,2,3 or even 12 when the efficay is the same for the serotypes 1 and 2.}
#'    \item{vaccine_type}{Vaccine type written as `<id><vaccine>`, where `<id>` is the identification of the `<vaccine>` type
#'    (i.e: for `tOPV`, <id> is `t` and for `bOPV`, <id> is `b`).}
#'    \item{dose_num}{Dose number for which the efficacy is given.}
#'    \item{efficacy}{Efficacy value for the given vaccine and dose. Should be between 0 and 1.}
#'    \item{from}{The first year the a given vaccine type is given. This is useful especially for the case
#'    where a vaccine type is given during a period of time (e.g tOPV has been withdrawn in 2016 for bOPV).}
#'    \item{to}{The last year the a given vaccine type is given}
#' }
#'
#' @source - dummy_efficacy: Generated data using
#'
#' @aliases dummy_efficacy efficacy_default
#'
#' @name efficacy_data
#' @docType data
'dummy_efficacy'

#' @rdname efficacy_data
#' @source - efficacy_default: From papers
"efficacy_default"
