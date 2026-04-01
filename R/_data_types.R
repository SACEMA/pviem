#' @title Fake country shapefile
#' @description A fake country shapefile for the package usage illustration purposes.
#'
#' @format A .geojson shapefile containing a fake country shapefile with administrative
#' 0, 1 and 2 boundaries.
#' @source Generated data
"fakeland"

#' @title Dummy data for Routine Immunization (RI)
#' @description A data frame containing dummy data for Routine Immunization (RI) across
#' [fakeland] country's administrative units for the period 2010-2025:
#' - monthly in [dummy_monthly_ri_data] dataset.
#' - yearly in [dummy_yearly_ri_data] dataset.
#'
#' @format A data frame with the following columns:
#' \describe{
#'   \item{prov_code}{Each province unique identifier (code). Matches `admin1_code` column
#'   in [fakeland] shapefile.}
#'   \item{dist_code}{Each district unique identifier (code). Matches `admin2_code` column
#'   in [fakeland] shapefile.}
#'   \item{year}{Year a specific vaccine dose has been administered during RI.}
#'   \item{month}{Month (1 to 12) a specific vaccine dose has been administered during RI.}
#'   \item{OPV0, OPV1, IPV1, IPV2}{A set of columns representing the number of doses
#'   administered in a given administrative unit yearly or monthly. Each column name is in
#'   the format `<vaccine><dose_num>` as per [prep_dummy_vs_info] data `dose` column values.}
#'   \item{live_births}{Number of live births in a specific administrative unit yearly or
#'   monthly.}
#' }
#'
#' @source Generated data
'dummy_monthly_ri_data'

#' @rdname dummy_monthly_ri_data
'dummy_yearly_ri_data'

#' @title Dummy data for live births seasonality
#' @description A data frame containing dummy data for live births distribution across the
#' 12 months of a year for [fakeland] administrative units.
#'
#' @format A data frame with the following columns:
#' \describe{
#'   \item{prov_code}{Each province unique identifier (code). Matches `admin1_code` column
#'   in [fakeland] shapefile.}
#'   \item{dist_code}{Each district unique identifier (code). Matches `admin2_code` column
#'   in [fakeland] shapefile.}
#'   \item{month}{Month index (1 to 12)}
#'   \item{live_births}{Number of live births or proportion of live births in each month of
#'   a year representing the birth seasonality. This column was previously named `births`
#'   but is now renamed to `live_births` to be consistent with [setup_pviem()] function
#'   requirements that birth column name should be the same in all related datasets.}
#' }
#'
#' @source Generated data
'dummy_birth_seasonality'

#' @title Dummy vaccination schedule table
#' @description A data frame containing dummy data for vaccination schedule in [fakeland]
#' country:
#' - [dummy_vs_info] dataset contains the vaccination schedule data in its raw format.
#' - [prep_dummy_vs_info] dataset contains the preprocessed vaccination schedule data.
#'
#' @format A data frame with the following columns:
#' \describe{
#'   \item{vaccine}{Vaccine name (i.e 'OPV').}
#'   \item{dose_num}{Dose number (i.e 1).}
#'   \item{dose}{Dose identifier in the format `<vaccine><dose_num>` (i.e 'OPV1').}
#'   \item{age}{Age the dose is given (in year for [prep_dummy_vs_info]).}
#'   \item{age_unit}{Unit of the age for [dummy_vs_info] ('week', 'month' or 'year').}
#' }
#'
#' @source [dummy_vs_info] is a generated data and [prep_dummy_vs_info] is its preprocessed
#' version using [preprocess_vs_info()] function.
'dummy_vs_info'

#' @rdname dummy_vs_info
'prep_dummy_vs_info'

#' @title Default vaccine efficacy estimates data
#' @description A data frame containing default vaccine efficacy estimates per serotype.
#' This dataset is used as default values for the vaccine efficacy in the absence of
#' user-provided data. The vaccine efficacy values are retrieved from the literature
#' and are based on the vaccine types and doses for Poliovirus.
#' - [efficacy_default] dataset contains the vaccine efficacy data in its raw format.
#' - [prep_dummy_efficacy] dataset contains the preprocessed vaccine efficacy data
#'   (which becomes n-doses efficacy estimates) using [preprocess_efficacy()] function
#'   and the vaccination schedule table (here, it is [dummy_vs_info] and that's why
#'   we use the name `prep_dummy_efficacy` instead of `prep_efficacy_default`). User
#'   should use their own vaccination schedule table to preprocess the [efficacy_default]
#'   dataset or their own vaccine efficacy data using the same function to have the
#'   correct efficacy values for their specific use case.
#'
#' @format A data frame with the following columns:
#' \describe{
#'   \item{type}{Whether the efficacy is per-dose or n-doses  ('per-dose' or 'n-dose').}
#'   \item{serotype}{Different serotypes of poliovirus (e.g., PV1, PV2, PV3). In the case
#'   the efficacy is the same for more than one serotype for a given vaccine type, the
#'   user can provide a single value with the serotype set to "PV" followed by the
#'   serotypes number (e.g., PV13).}
#'   \item{vaccine}{Vaccine name (i.e 'OPV') as in the vaccination schedule table's
#'   `vaccine` column (see [dummy_vs_info] data).}
#'   \item{vaccine_type}{Type of vaccine. Note that the type of vaccine is not the same
#'   as the vaccine name. The types of vaccines are the different variant of the vaccine
#'   used in the vaccination schedule. For example, "tOPV" and "bOPV" are two types of OPV
#'   vaccines.}
#'   \item{dose_num}{Ordinal number of each vaccine dose (e.g., 1, 2, 3) as in the
#'   vaccination schedule table's `dose_num` column (see [dummy_vs_info] data).}
#'   \item{dose}{Dose identifier in the format `<vaccine><dose_num>` (i.e 'OPV1') as in the
#'   vaccination schedule table's `dose` column (see [dummy_vs_info] data).}
#'   \item{efficacy}{Efficacy value which is a numeric value between 0 and 1, representing
#'   the probability of the vaccine to protect against poliovirus infection.}
#'   \item{from, to}{First/last year the a given vaccine type is given. This is useful
#'   especially for the case where a vaccine type is given during a period of time (e.g
#'   tOPV has been withdrawn in 2016 for bOPV). May be `NA` assuming 'from/until the
#'   beginning of the study'.}
#' }
#'
#' @note
#'  It is important to note that when the `type` is "n-doses", the `efficacy` value should
#'  be given for each dose for the corresponding vaccine. However, if the `type` is
#'  "per-dose", the `efficacy` might be given for the first dose only if it is the same for
#'  all doses.
#'
#' @source [efficacy_default] is retrieved from the literature, while [prep_dummy_efficacy]
#' is its preprocessed version using [preprocess_efficacy()] with [dummy_vs_info] data.
'efficacy_default'

#' @rdname efficacy_default
'prep_dummy_efficacy'

#' @title Preprocessed vaccine efficacy dummy data
#' @description `r lifecycle::badge("deprecated")` A data frame containing preprocessed dummy
#' data for vaccine efficacy in [fakeland] country using [preprocess_efficacy()]. This dataset
#' is deprecated and will be removed in future versions. Use [prep_dummy_efficacy] instead.
#' This dataset is deprecated and will be removed in future versions. Please use
#' [prep_dummy_efficacy] instead.
#'
#' @format A data frame with the following columns:
#' \describe{
#'   \item{serotype}{Different serotypes of poliovirus (e.g., PV1, PV2, PV3). In the case
#'   the efficacy is the same for more than one serotype for a given vaccine type, the user
#'   can provide a single value with the serotype set to "PV" followed by the serotypes
#'   number (e.g., PV13).}
#'   \item{vaccine}{Vaccine name (i.e 'OPV').}
#'   \item{vaccine_type}{Type of vaccine. Note that the type of vaccine is not the same as
#'   the vaccine name. The types of vaccines are the different variant of the vaccine used
#'   in the vaccination schedule. For example, "tOPV" and "bOPV" are two types of OPV
#'   vaccines.}
#'   \item{dose}{Dose identifier which is the concatenation of `vaccine` and `dose_num`
#'   columns in [dummy_vs_info] data (i.e 'OPV1').}
#'   \item{efficacy}{n-doses efficacy of each vaccine dose. This is a numeric value between
#'   0 and 1, representing the probability of the vaccine to protect against poliovirus
#'   infection after getting n doses of the vaccine.}
#'   \item{from, to}{First/last year the a given vaccine type is given. This is useful
#'   especially for the case where a vaccine type is given during a period of time (e.g tOPV
#'   has been withdrawn in 2016 for bOPV). May be `NA` assuming 'from/until the beginning of
#'   the study'.}
#' }
#'
#' @note
#'  It is important to note that when the `type` is "n-doses", the `efficacy` value should be
#'  given for each dose for the corresponding vaccine. However, if the `type` is "per dose",
#'  the `efficacy` might be given for the first dose only. That case assume that the per dose
#'  efficacy is the same for all doses.
#'
#' @source Preprocessed [efficacy_default] using [preprocess_efficacy()] function and
#' [dummy_vs_info] data.
'prep_efficacy_default'


#' @title Dummy Routine Immunization (RI) data
#' @description `r lifecycle::badge("deprecated")` A data frame containing dummy data for
#' Routine Immunization (RI) in [fakeland] country. This dataset is deprecated and will be
#' removed in future versions. Please use either [dummy_monthly_ri_data] or
#' [dummy_yearly_ri_data] instead.
#'
#' @format A data frame with the following columns:
#' \describe{
#'   \item{dist_code}{Each district unique identifier (code).}
#'   \item{year}{Year the doses distributed have been recorded.}
#'   \item{OPV0, OPV1, IPV1, IPV2}{A set of columns representing the doses distributed
#'   in a given district in a given year. Each column name is in the format
#'   `<vaccine><dose_num>` as per [prep_dummy_vs_info] data `dose` column values.}
#' }
#'
#' @source Generated data.
'dummy_ri_data'

#' @title Dummy data for live births
#' @description `r lifecycle::badge("deprecated")` A data frame containing dummy data for
#' live births in a given district in a given year in [fakeland] country. This dataset is
#' deprecated and will be removed in future versions. It is now required to include the
#' live births data in the Routine Immunization data instead as in [dummy_monthly_ri_data]
#' or [dummy_yearly_ri_data].
#'
#' @format A data frame with the following columns:
#' \describe{
#'   \item{dist_code}{Each district unique identifier (code). Should match the district
#'   codes in the shapefile.}
#'   \item{year}{Year the live births have been recorded.}
#'   \item{live_births}{Number of live births in a given district in a given year.}
#' }
#'
#' @source Generated data
'dummy_live_births'
