#' Fake country shapefile
#'
#' A fake country shapefile for the package usage illustration purposes.
#'
#' @format A .geojson file containing a fake country shapefile with administrative 0, 1 and 2 boundaries.
#' @source Generated data
"fakeland"

#' Dummy data for live births
#'
#' A data frame containing dummy data for live births in a given district in a given year in [fakeland] country.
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
'dummy_live_births'

#' Dummy data for live births seasonality
#'
#' A data frame containing dummy data for live births distribution across the 12 months of a year in [fakeland] country.
#' It also represents the format of the births seasonality data that is expected by the package functions.
#'
#' @format A data frame with the following columns:
#' \describe{
#'   \item{dist_code}{Each district unique identifier (code). Should match the district codes in the shapefile.}
#'   \item{month}{Month number in a year (1 to 12)}
#'   \item{births}{Number of live births or proportion of live births in each month of a year representing the birth
#'   seasonality.}
#' }
#'
#' @source Generated data
'dummy_birth_seasonality'

#' Dummy data for live births distribution
#' `r lifecycle::badge("deprecated")`
#'
#' @description
#' A data frame containing dummy data for live births distribution across the 12 months of a year in [fakeland] country.
#' It also represents the format of the live births distribution data that is expected by the package functions.
#'
#' This dataset is deprecated. Please use [dummy_birth_seasonality] instead.
#'
#' @format A data frame with the following columns:
#' \describe{
#'   \item{dist_code}{Each district unique identifier (code). Should match the district codes in the shapefile.}
#'   \item{month}{Month number in a year (1 to 12)}
#'   \item{birth_prop}{Proportion of live births in each month. This should be a numeric value between 0 and 1,
#'   representing the proportion of live births in that month compared to the total number of live births in the year.
#'   It should sum to 1 for each district across all months.}
#' }
#'
#' @source Generated data
'dummy_birth_distro'

#' Dummy data for vaccination schedule
#'
#' A data frame containing dummy data for vaccination schedule in [fakeland] country.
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
'dummy_vs_info'

#' Preprocessed dummy data for vaccination schedule
#'
#' A data frame containing preprocessed dummy data for vaccination schedule in [fakeland] country using [preprocess_vs_info()]
#' function.
#'
#' @format A data frame with the following columns:
#' \describe{
#'    \item{vaccine}{Vaccine name (i.e 'OPV').}
#'    \item{dose}{Dose identifier which is the concatenation of `vaccine` and `dose_num` columns in [dummy_vs_info] data (i.e 'OPV1').}
#'    \item{age}{Age the dose is given in year.}
#' }
#'
#' @source Preprocessed [dummy_vs_info] using [preprocess_vs_info()] function.
'prep_dummy_vs_info'

#' Dummy data for Routine Immunization (RI)
#'
#' A data frame containing dummy data for Routine Immunization (RI) in [fakeland] country.
#' It also represents the format of the RI data that is expected by the package functions.
#'
#' @format A data frame with the following columns:
#' \describe{
#'    \item{dist_code}{Each district unique identifier (code).}
#'    \item{year}{Year the doses distributed have been recorded.}
#'    \item{OPV0, OPV1, IPV1, IPV2}{A set of columns representing the doses distributed in a given district in a given year.
#'    Each column name is in the format `<vaccine><dose number>`, where `<vaccine>` is either "OPV" or "IPV" other vaccine
#'    and `<dose number>` is an integer indicating the dose number as in [dummy_vs_info] data frame.}
#' }
#'
#' @source Generated data.
'dummy_ri_data'

#' Dummy data for vaccine efficacy
#'
#' A data frame containing dummy data for vaccine efficacy in [fakeland] country.
#' It also represents the format of the RI data that is expected by the package functions.
#'
#' @format A data frame with the following columns:
#' \describe{
#'    \item{type}{Whether the efficacy is per-dose or n-doses  ('per-dose' or 'n-dose').}
#'    \item{serotype}{Different serotypes of poliovirus (e.g., PV1, PV2, PV3). In the case the efficacy is the same for more
#'    than one serotype for a given vaccine type, the user can provide a single value with the serotype set to "PV" followed by
#'    the serotypes number (e.g., PV13).}
#'    \item{vaccine_type}{Type of vaccine. Note that the type of vaccine is not the same as the vaccine name. The types of
#'    vaccines are the different variant of the vaccine used in the vaccination schedule. For example, "tOPV" and "bOPV" are two
#'    types of OPV vaccines.}
#'    \item{dose_num}{Ordinal number of each vaccine dose (e.g., 1, 2, 3).}
#'    \item{efficacy}{Efficacy value which is a numeric value between 0 and 1, representing the probability
#'    of the vaccine to protect against poliovirus infection.}
#'    \item{from, to}{First/last year the a given vaccine type is given. This is useful especially for the case
#'    where a vaccine type is given during a period of time (e.g tOPV has been withdrawn in 2016 for bOPV).
#'    May be `NA` assuming 'from/until the beginning of the study'.}
#' }
#'
#' @note
#'  It is important to note that when the `type` is "n-doses", the `efficacy` value should be given for each dose
#'  for the corresponding vaccine. However, if the `type` is "per dose", the `efficacy` might be given for the first
#'  dose only. That case assume that the per dose efficacy is the same for all doses.
#'
#' @source Retrieved from the literature.
'efficacy_default'

#' Preprocessed vaccine efficacy dummy data
#'
#' A data frame containing preprocessed dummy data for vaccine efficacy in [fakeland] country using [preprocess_efficacy()].
#'
#' @format A data frame with the following columns:
#' \describe{
#'    \item{serotype}{Different serotypes of poliovirus (e.g., PV1, PV2, PV3). In the case the efficacy is the same for more
#'    than one serotype for a given vaccine type, the user can provide a single value with the serotype set to "PV" followed by
#'    the serotypes number (e.g., PV13).}
#'    \item{vaccine}{Vaccine name (i.e 'OPV').}
#'    \item{vaccine_type}{Type of vaccine. Note that the type of vaccine is not the same as the vaccine name. The types of
#'    vaccines are the different variant of the vaccine used in the vaccination schedule. For example, "tOPV" and "bOPV" are two
#'    types of OPV vaccines.}
#'    \item{dose}{Dose identifier which is the concatenation of `vaccine` and `dose_num` columns in [dummy_vs_info] data (i.e 'OPV1').}
#'    \item{efficacy}{n-doses efficacy of each vaccine dose. This is a numeric value between 0 and 1, representing the probability
#'    of the vaccine to protect against poliovirus infection after getting n doses of the vaccine.}
#'    \item{from, to}{First/last year the a given vaccine type is given. This is useful especially for the case
#'    where a vaccine type is given during a period of time (e.g tOPV has been withdrawn in 2016 for bOPV).
#'    May be `NA` assuming 'from/until the beginning of the study'.}
#' }
#'
#' @note
#'  It is important to note that when the `type` is "n-doses", the `efficacy` value should be given for each dose
#'  for the corresponding vaccine. However, if the `type` is "per dose", the `efficacy` might be given for the first
#'  dose only. That case assume that the per dose efficacy is the same for all doses.
#'
#' @source Preprocessed [efficacy_default] using [preprocess_efficacy()] function and [prep_dummy_vs_info] data.
'prep_efficacy_default'
