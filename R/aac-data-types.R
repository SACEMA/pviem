#' @title Fake country shapefile for illustrations
#' @description
#' A synthetic administrative boundary dataset for a fictional country called "Fakeland",
#' designed for package demonstration, testing, and example workflows.
#'
#' @format An [`sf`][sf::sf] data frame with 40 rows, containing administrative
#' boundaries at three levels:
#' \describe{
#'   \item{country}{`[character]` Country name (constant: "Fakeland").}
#'   \item{admin1_code}{`[character]` Province-level unique identifier (e.g., "PR_A", "PR_B").}
#'   \item{admin1_name}{`[character]` Province name (e.g., "Province A", "Province B").}
#'   \item{admin2_code}{`[character]` District-level unique identifier (e.g., "A01", "B03").}
#'   \item{admin2_name}{`[character]` District name (e.g., "District 1 of Province A").}
#'   \item{geometry}{`[sfc_POLYGON]` Polygon geometry for admin2 level.}
#' }
#'
#' @details
#' ## Administrative hierarchy
#' Fakeland has 6 provinces and 40 districts. An excerpt of the hierarchy:
#' ```
#' Fakeland (country)
#' ├── Province A (PR_A)
#' │   ├── District A01
#' │   ├── District A02
#' │   └── ...
#' ├── Province B (PR_B)
#' │   ├── District B01
#' │   └── ...
#' └── ...
#' ```
#'
#' ## Usage in package functions
#' This shapefile is used by:
#' - [get_neighbors()]: For computing neighboring administrative units based on shared boundaries.
#'
#' @seealso
#' [dummy_monthly_ri_data], [dummy_yearly_ri_data], [dummy_birth_seasonality],
#' [dummy_vs_info], [prep_dummy_vs_info], [efficacy_default], [prep_dummy_efficacy],
#' [get_neighbors()], [config_pviem()]
#'
#' @source Generated data for illustrative purposes
#' @examples
#' # Number of districts in each province
#' table(fakeland$admin1_code)
#'
#' # Plot the administrative boundaries
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   ggplot2::ggplot(fakeland) +
#'     ggplot2::geom_sf(ggplot2::aes(fill = admin1_code)) +
#'     ggplot2::theme_minimal() +
#'     ggplot2::labs(title="Fakeland map", fill = "Admin1 code")
#' }
"fakeland"

#' @title Monthly routine immunization (RI) dummy data
#' @description
#' A data frame containing dummy data for routine immunization (RI) across
#' [fakeland] country's administrative units monthly for the period
#' `r paste0(range(dummy_monthly_ri_data$year), collapse = " to ")`.
#'
#' @format A data frame with `r nrow(dummy_monthly_ri_data)` rows and `r ncol(dummy_monthly_ri_data)`
#' columns:
#' \describe{
#'   \item{prov_code, dist_code}{`[character]` Administrative units identifiers (Province and District
#'   unique identifiers here). Matches `admin1_code` and `admin2_code` in [fakeland]. For the user's
#'   data, these column names should be the same as those specified in `admin` argument of [config_pviem()].
#'   The user does not need to have two columns as here to identify the administrative units. This design
#'   is mainly for the possibility to estimate immunity at different administrative levels (e.g., national,
#'   provincial, etc.). See [config_pviem()] for more details about the column mappings and
#'   [summarize_immunity_samples()] for how the administrative unit identifiers are used to compute immunity
#'   at different administrative levels.}
#'   \item{year}{`[integer]` Year of vaccine administration (e.g., 2010).}
#'   \item{month}{`[integer]` Month index (1 to 12). For the user's data, this column name
#'   should be the same as that specified in `month` argument of [config_pviem()] if the
#'   `monthly` argument is set to `TRUE`.}
#'   \item{OPV0, OPV1, IPV1, IPV2}{`[numeric]` Number of doses administered per month.
#'     Column format: `<vaccine><dose_num>` as per the preprocessed vaccine information table
#'     [prep_dummy_vs_info] `dose` column values. Not all dose names in the vaccination schedule table need
#'     to be present in the data, but those that are present should follow the requirements defined
#'     in [prep_dummy_vs_info] for `dose` column values.}
#'   \item{live_births}{`[numeric]` Number of live births in the administrative unit per month. For the
#'   user's data, this column name should be the same as that specified in `birth` argument of
#'   [config_pviem()].}
#' }
#'
#' @section Important notes:
#' - Monthly data provides finer temporal resolution for seasonality analysis
#' - Zero doses should be explicitly recorded as `0` (not missing)
#' - Missing values (`NA`) are allowed only for dose columns
#'
#' @seealso
#' [dummy_yearly_ri_data], [dummy_birth_seasonality], [prep_dummy_vs_info],
#' [compute_immunity_sample()], [validate_ri_data()], [config_pviem()]
#'
#' @source Generated data for package examples
#' @examples
#' \dontshow{
#' # Save the user's configuration, then reset it to the default one. The
#' # default does not match the columns of this dataset, which guarantees that
#' # the first validation below fails as shown, whatever configuration the user
#' # had set before running this example.
#' .old_config <- get_pviem_config()
#' config_pviem()
#' }
#' # View the data as a tibble (first rows and column types only)
#' if (requireNamespace("dplyr", quietly = TRUE)) {
#'   dplyr::as_tibble(dummy_monthly_ri_data)
#' }
#'
#' # Period covered and number of districts
#' range(dummy_monthly_ri_data$year)
#' length(unique(dummy_monthly_ri_data$dist_code))
#'
#' # Missing values are allowed in the dose columns only
#' doses <- c("OPV0", "OPV1", "IPV1", "IPV2")
#' colSums(is.na(dummy_monthly_ri_data[doses]))
#'
#' # Validation fails with the default configuration, which expects yearly
#' # data and a single administrative column, `dist_code`
#' try(validate_ri_data(dummy_monthly_ri_data, prep_dummy_vs_info))
#'
#' # It passes once pviem knows which columns identify the administrative
#' # units and that the data are monthly
#' config_pviem(admin = c("prov_code", "dist_code"), monthly = TRUE)
#' validate_ri_data(dummy_monthly_ri_data, prep_dummy_vs_info)
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
#' }
"dummy_monthly_ri_data"

#' @title Yearly routine immunization (RI) dummy data
#' @description
#' A data frame containing dummy data for routine immunization (RI) across
#' [fakeland] country's administrative units yearly for the period
#' `r paste0(range(dummy_yearly_ri_data$year), collapse = " to ")`.
#'
#' @format A data frame with `r nrow(dummy_yearly_ri_data)` rows and `r ncol(dummy_yearly_ri_data)` columns:
#' \describe{
#'   \item{prov_code, dist_code}{`[character]` As defined in [dummy_monthly_ri_data].}
#'   \item{year}{`[integer]` As defined in [dummy_monthly_ri_data].}
#'   \item{OPV0, OPV1, IPV1, IPV2}{`[numeric]` As defined in [dummy_monthly_ri_data] but per year.}
#'   \item{live_births}{`[numeric]` As defined in [dummy_monthly_ri_data] but per year.}
#' }
#'
#' @details
#'
#' ## Important notes
#' - Zero doses should be explicitly recorded as `0` (not missing)
#' - Missing values (`NA`) are allowed only for dose columns
#'
#' ## When to use yearly or monthly data
#' - **Yearly**: When monthly variation is not needed or data not available
#' - **Monthly**: For seasonality analysis or when birth seasonality is important
#'
#' @seealso
#' [dummy_monthly_ri_data], [dummy_birth_seasonality], [prep_dummy_vs_info],
#' [compute_immunity_sample()], [validate_ri_data()], [config_pviem()]
#'
#' @source Generated data for package examples
#' @examples
#' \dontshow{
#' # Save the user's configuration, then reset it to the default one. The
#' # default does not match the columns of this dataset, which guarantees that
#' # the first validation below fails as shown, whatever configuration the user
#' # had set before running this example.
#' .old_config <- get_pviem_config()
#' config_pviem()
#' }
#' # View the data as a tibble (first rows and column types only)
#' if (requireNamespace("dplyr", quietly = TRUE)) {
#'   dplyr::as_tibble(dummy_yearly_ri_data)
#' }
#'
#' # Missing values are allowed in the dose columns only
#' doses <- c("OPV0", "OPV1", "IPV1", "IPV2")
#' colSums(is.na(dummy_yearly_ri_data[doses]))
#'
#' # Rough coverage of the first OPV dose: doses given per live birth
#' summary(dummy_yearly_ri_data$OPV1 / dummy_yearly_ri_data$live_births)
#'
#' # Validation fails with the default configuration, which expects a single
#' # administrative column, `dist_code`
#' try(validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info))
#'
#' # It passes once pviem knows which columns identify the administrative units
#' config_pviem(admin = c("prov_code", "dist_code"))
#' validate_ri_data(dummy_yearly_ri_data, prep_dummy_vs_info)
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
#' }
"dummy_yearly_ri_data"

#' @title Birth seasonality dummy data
#' @description
#' A data frame containing dummy data for live births distribution across the
#' 12 months of a single year for [fakeland] administrative units.
#'
#' @format A data frame with `r nrow(dummy_birth_seasonality)` rows and
#' `r ncol(dummy_birth_seasonality)` columns:
#' \describe{
#'   \item{prov_code, dist_code}{`[character]` As defined in [dummy_monthly_ri_data].}
#'   \item{month}{`[integer]` As defined in [dummy_monthly_ri_data].}
#'   \item{live_births}{`[numeric]` As defined in [dummy_monthly_ri_data].}
#' }
#'
#' @details
#' ## Seasonality patterns
#' The `live_births` column can represent either:
#' - **Counts**: Actual monthly birth numbers
#' - **Proportions**: Relative birth distribution per administrative unit
#'
#' ## Assumptions
#' - Birth seasonality pattern is consistent across all years
#' - Pattern repeats annually
#'
#' ## Important notes
#' This dataset is not required, but if provided, it should contain 12 rows per administrative unit
#' (one for each month). It is used to adjust the shifting in [shift_doses()] for better seasonality
#' representation when monthly routine immunization data is not available.
#' Values must be non-negative, each administrative unit must have all months 1 through 12,
#' and the values for each administrative unit must have a positive total. Counts and
#' proportions are treated equivalently because [compute_shift_prop()] normalizes them within
#' each administrative unit.
#'
#' @seealso
#' [dummy_monthly_ri_data], [dummy_yearly_ri_data], [shift_doses()], [compute_shift_prop()],
#' [validate_birth_seasonality()], [config_pviem()]
#'
#' @source Generated data for package examples
#' @examples
#' \dontshow{
#' # Save the user's configuration, then reset it to the default one. The
#' # default does not match the columns of this dataset, which guarantees that
#' # the first validation below fails as shown, whatever configuration the user
#' # had set before running this example.
#' .old_config <- get_pviem_config()
#' config_pviem()
#' }
#' # View the data as a tibble (first rows and column types only)
#' if (requireNamespace("dplyr", quietly = TRUE)) {
#'   dplyr::as_tibble(dummy_birth_seasonality)
#' }
#'
#' # Every district has one value per month
#' table(table(dummy_birth_seasonality$dist_code))
#'
#' # Share of the country's births in each month
#' births <- tapply(
#'   dummy_birth_seasonality$live_births,
#'   dummy_birth_seasonality$month,
#'   sum
#' )
#' round(births / sum(births), 3)
#'
#' # Validation fails with the default configuration, which expects a single
#' # administrative column, `dist_code`
#' try(validate_birth_seasonality(dummy_birth_seasonality))
#'
#' # It passes once pviem knows which columns identify the administrative units
#' config_pviem(admin = c("prov_code", "dist_code"))
#' validate_birth_seasonality(dummy_birth_seasonality)
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
#' }
"dummy_birth_seasonality"

#' @title Vaccination schedule dummy table
#' @description
#' A data frame containing dummy data for the vaccination schedule in [fakeland]
#' country in its raw format, specifying when each vaccine dose should be administered.
#'
#' @format A data frame with `r nrow(dummy_vs_info)` rows and `r ncol(dummy_vs_info)` columns:
#' \describe{
#'   \item{vaccine}{`[character]` Vaccine name (e.g., 'OPV', 'IPV').}
#'   \item{dose_num}{`[numeric]` Whole-number dose number (0, 1, 2, ...).}
#'   \item{age}{`[numeric]` Age at which the dose is given.}
#'   \item{age_unit}{`[character]` Unit of age: 'week', 'month', or 'year'.}
#' }
#'
#' @details
#'
#' ## Schedule validation rules
#'
#' 1. Dose numbers must be:
#'   - consecutive starting from 0 or 1 for each vaccine (e.g., 0, 1, 2 or 1, 2, 3)
#'   - one digit numbers (0-9) assuming that vaccination schedules rarely have more than 9
#'     doses per vaccine.
#' 2. Ages should be non-decreasing with dose number
#' 3. Age units should be one of 'week', 'month', or 'year' case-insensitive.
#'
#' See **Validation rules** section in [validate_vs_info()] for more details on validation rules.
#'
#' ## This dataset
#' ```md
#' vaccine | dose_num | age | age_unit
#' --------|----------|-----|----------
#' OPV     | 0        | 0   | week     (birth dose)
#' OPV     | 1        | 6   | week     (6 weeks)
#' IPV     | 1        | 6   | week     (6 weeks)
#' IPV     | 2        | 6   | month    (6 months)
#' ```
#'
#' @seealso
#' [prep_dummy_vs_info] for preprocessed version,
#' [preprocess_vs_info()] for preprocessing function,
#' [validate_vs_info()] for validation function
#'
#' @source Generated data for package examples
#' @examples
#' # View the raw schedule as a tibble (first rows and column types only)
#' if (requireNamespace("dplyr", quietly = TRUE)) {
#'   dplyr::as_tibble(dummy_vs_info)
#' }
#'
#' # Validate the raw schedule (an error if it is invalid)
#' validate_vs_info(dummy_vs_info, preprocessed = FALSE)
#'
#' # Preprocess it: ages in years and one `dose` identifier per dose
#' preprocess_vs_info(dummy_vs_info)
"dummy_vs_info"

#' @title Preprocessed vaccination schedule dummy table
#' @description
#' A data frame containing dummy data for vaccination schedule in [fakeland]
#' country in its preprocessed format, ready for use in immunity estimation.
#'
#' @format A data frame with `r nrow(prep_dummy_vs_info)` rows and `r ncol(prep_dummy_vs_info)`
#' columns:
#' \describe{
#'   \item{vaccine}{`[character]` Vaccine name (e.g., 'OPV').}
#'   \item{dose}{`[character]` Dose identifier: `<vaccine><dose_num>` (e.g., 'OPV1').}
#'   \item{age}{`[numeric]` Age the dose is given in years (converted to consistent unit).}
#' }
#'
#' @details
#'
#' ## Preprocessing steps
#'
#' The [preprocess_vs_info()] function performs:
#' 1. Validates the input (the raw schedule table) against the rules specified for [dummy_vs_info].
#'    See **Validation rules** section in [validate_vs_info()] for details on validation rules.
#' 2. Converts all ages to a consistent unit (years)
#' 3. Creates the `dose` with the format  `<vaccine><dose_num>` (e.g., 'OPV1') from the raw
#'    schedule table (see [dummy_vs_info]). In case you are creating the preprocessed table manually,
#'    adding leading zeros to dose numbers is not allowed (i.e., 'VAX01' is not valid if `vaccine` is
#'    'VAX' but it is if `vaccine` is 'VAX0').
#' 4. Removes the `dose_num` and `age_unit` columns.
#'
#' See [preprocess_vs_info()] for more details about the steps.
#'
#' @seealso
#' [dummy_vs_info] for raw format,
#' [preprocess_vs_info()] for preprocessing function,
#' [prep_dummy_efficacy] for related preprocessed efficacy data,
#' [validate_vs_info()] for validation function
#'
#' @source Reprocessed [dummy_vs_info] using [preprocess_vs_info()]
#' @examples
#' # View the preprocessed schedule as a tibble (first rows and column types only)
#' if (requireNamespace("dplyr", quietly = TRUE)) {
#'   dplyr::as_tibble(prep_dummy_vs_info)
#' }
#'
#' # Validate the preprocessed schedule (an error if it is invalid)
#' validate_vs_info(prep_dummy_vs_info, preprocessed = TRUE)
#'
#' # It is the raw schedule after preprocessing
#' prep <- preprocess_vs_info(dummy_vs_info)
#' all.equal(as.data.frame(prep), prep_dummy_vs_info)
"prep_dummy_vs_info"

#' @title Default vaccine efficacy estimates data
#' @description
#' A data frame containing default vaccine efficacy estimates per serotype for Poliovirus from
#' published literature. Used as default when user-provided efficacy data is unavailable and
#' the study concerns poliovirus `OPV` and `IPV` vaccines. This data also shows the vaccine
#' efficacy estimates in its raw format.
#'
#' @format A data frame with `r nrow(efficacy_default)` rows and `r ncol(efficacy_default)` columns:
#' \describe{
#'   \item{serotype}{`[character]` The disease serotype (Poliovirus in this case). Format: `<disease><number>`
#'   with `<disease>` being a string representing the disease (e.g., "PV" for Poliovirus) and `<number>`
#'   being 1, 2, ..., to distinguish serotypes, `<number>` can be a combination of numbers for multiple
#'   serotypes (e.g., "13" for PV1 and PV3).}
#'   \item{vaccine_type}{`[character]` Vaccine variant. Format: `<prefix><vaccine>` where prefix
#'   distinguishes variants (e.g., "tOPV", "bOPV", "mOPV1").}
#'   \item{dose_num}{`[integer]` Dose number (1, 2, 3, ...). Must conform to the rules specified for the
#'   `dose_num` column of [dummy_vs_info].}
#'   \item{efficacy}{`[numeric]` Efficacy value between 0 and 1.}
#'   \item{type}{`[character]` Either 'per-dose' (measured per individual dose) or 'n-doses'
#'   (measured per number of doses received). Case is ignored and the dash may be any separator,
#'   e.g. 'per dose' or 'n_doses' (this dataset uses 'per dose' and 'n-doses').}
#'   \item{from, to}{`[integer]` First/last year this vaccine type was used. May be `NA` meaning
#'   'from/to anytime'. This is used to handle historical vaccine changes (e.g., Poliovirus tOPV vaccine
#'   withdrawal in 2016). Overlapping vaccine use (e.g., tOPV and bOPV used in the same year) is not
#'   currently supported.}
#' }
#'
#' @details
#'
#' ## Efficacy interpretation
#' - **per-dose**: Efficacy applies to each individual dose. This is most of the time the same for all
#' doses for the specific vaccine variant but is allowed to be different between doses as well. When the
#' same, only the first dose needs to be specified.
#' - **n-dose**: Efficacy applies to the cumulative number of doses received. An efficacy value should be
#' given for each dose for the corresponding vaccine variant and should be **non-decreasing** with the number
#'  of doses. For example, if the efficacy for 1 dose is 0.5, the efficacy for 2 doses should be at least
#' 0.5 and so on.
#'
#' ## Serotype notation `<disease><number>`
#' `<disease>` should be consistent for all serotypes.
#' - `PV1`: Serotype 1 specific
#' - `PV3`: Serotype 3 specific
#' - `PV13`: Same efficacy applies to both serotypes 1 and 3. This is used when the efficacy is the same for
#' more than one serotype for a given vaccine variant. This spares the user from having to specify the same
#' efficacy value for each serotype separately which is also fine but might be more tedious.
#'
#' If the disease has only one serotype or dealing with a single serotype, the serotype can just be the
#' `<disease>` (e.g., "PV") without the number.
#'
#' @seealso
#' [prep_dummy_efficacy] for the preprocessed,
#' [preprocess_efficacy()] for preprocessing function,
#' [validate_efficacy()] for validation function
#'
#' @source Estimates retrieved from peer-reviewed literature. The exact references and
#' their mapping to individual rows are not currently recorded in the repository and should
#' be added to make the dataset fully traceable.
#' @examples
#' # View the raw efficacy estimates as a tibble (first rows and column types only)
#' if (requireNamespace("dplyr", quietly = TRUE)) {
#'   dplyr::as_tibble(efficacy_default)
#' }
#'
#' # Validate the estimates against the raw schedule (an error if invalid)
#' validate_efficacy(efficacy_default, dummy_vs_info, preprocessed = FALSE)
#'
#' # Efficacy type of each vaccine variant
#' table(efficacy_default$vaccine_type, efficacy_default$type)
#'
#' # Preprocess them for a given schedule: n-dose efficacy per serotype
#' preprocess_efficacy(efficacy_default, dummy_vs_info)
"efficacy_default"

#' @title Preprocessed vaccine efficacy dummy data
#' @description
#' A data frame containing the preprocessed vaccine efficacy data (converted to n-doses
#' efficacy estimates) using [preprocess_efficacy()] and the vaccination schedule
#' [dummy_vs_info].
#'
#' @format A data frame with `r nrow(prep_dummy_efficacy)` rows and `r ncol(prep_dummy_efficacy)` columns:
#' \describe{
#'   \item{serotype}{`[character]` As in [efficacy_default].}
#'   \item{vaccine}{`[character]` Vaccine name (e.g., 'OPV') extracted from `vaccine_type`. Must
#'   match the same column in [dummy_vs_info] but can cover more vaccines than in the vaccination schedule.}
#'   \item{vaccine_type}{`[character]` As in [efficacy_default].}
#'   \item{dose}{`[character]` Dose identifier: `<vaccine><dose_num>` (e.g., 'OPV1'). Must conform
#'   to the rules specified for the same column of [prep_dummy_vs_info] but may cover more doses
#'   than those specified in the vaccination schedule.}
#'   \item{efficacy}{`[numeric]` n-doses efficacy value between 0 and 1.}
#'   \item{from, to}{`[integer]` First/last year this vaccine type was used. May be `NA` meaning
#'   'from/to anytime'.}
#' }
#'
#' @details
#' ## Preprocessing steps
#' The [preprocess_efficacy()] function:
#' 1. Converts per-dose efficacy to n-doses format
#' 2. Broadcasts efficacy values across serotypes when combined serotype notation (e.g., PV13) is used.
#' 3. Validates dose consecutiveness
#' 4. Ensures efficacy values are between 0 and 1
#'
#' ## Important note
#' This dataset uses the dummy vaccination schedule ([dummy_vs_info]) for preprocessing.
#' For real analyses, users should preprocess [efficacy_default] with their own
#' vaccination schedule using [preprocess_efficacy()].
#'
#' @seealso
#' [efficacy_default] for raw efficacy data,
#' [preprocess_efficacy()] for preprocessing function,
#' [prep_dummy_vs_info] for corresponding schedule,
#' [validate_efficacy()] for validation function
#'
#' @source Preprocessed [efficacy_default] using [preprocess_efficacy()] and [dummy_vs_info]
#' @examples
#' # View the preprocessed efficacy as a tibble (first rows and column types only)
#' if (requireNamespace("dplyr", quietly = TRUE)) {
#'   dplyr::as_tibble(prep_dummy_efficacy)
#' }
#'
#' # Validate the preprocessed estimates (an error if they are invalid)
#' validate_efficacy(prep_dummy_efficacy, dummy_vs_info, preprocessed = TRUE)
#'
#' # It is efficacy_default after preprocessing with the dummy schedule
#' prep <- preprocess_efficacy(efficacy_default, dummy_vs_info)
#' all.equal(as.data.frame(prep), prep_dummy_efficacy)
#'
#' # A per-dose efficacy e becomes 1 - (1 - e)^n after n doses: bOPV has a
#' # per-dose efficacy of 0.63, so 2 doses (OPV0 and OPV1) give
#' 1 - (1 - 0.63)^2
"prep_dummy_efficacy"

#' @title Preprocessed vaccine efficacy dummy data
#' @description `r lifecycle::badge("deprecated")` This dataset is deprecated and will be
#' removed in future versions. Use [prep_dummy_efficacy] instead.
#'
#' @seealso [prep_dummy_efficacy] for the updated preprocessed efficacy data
#' @source Preprocessed [efficacy_default] using [preprocess_efficacy()] function and
#' [dummy_vs_info] data.
'prep_efficacy_default'

#' @title Dummy routine immunization (RI) data
#' @description
#' `r lifecycle::badge("deprecated")`
#'
#' This dataset is **deprecated** as of version 0.2.0 and will be removed in future versions.
#' Please use [dummy_monthly_ri_data] or [dummy_yearly_ri_data] instead.
#'
#' @format A data frame with `r nrow(dummy_ri_data)` rows and `r ncol(dummy_ri_data)` columns:
#' \describe{
#'   \item{dist_code}{`[factor]` District unique identifier.}
#'   \item{year}{`[integer]` Year doses were recorded.}
#'   \item{OPV0, OPV1, IPV1, IPV2}{`[integer]` Number of doses distributed.}
#' }
#'
#' @details
#' ## Migration guide
#' - **Setup**: Use [config_pviem()] to specify column mappings and data structure (monthly vs yearly).
#' - **For monthly analysis**: Use `dummy_monthly_ri_data` (includes `month` column)
#' - **For yearly analysis**: Use `dummy_yearly_ri_data` (yearly aggregates)
#' - **Live births**: Now included in RI data, not separate
#'
#' ## Why deprecated?
#' The new format provides:
#' 1. Clearer distinction between monthly and yearly data
#' 2. Province-level codes for hierarchical analysis
#' 3. Integrated live births column
#'
#' @seealso
#' [dummy_monthly_ri_data], [dummy_yearly_ri_data], [config_pviem()]
#'
#' @source Generated data (deprecated)
"dummy_ri_data"

#' @title Dummy data for live births
#' @description
#' `r lifecycle::badge("deprecated")`
#'
#' This dataset is **deprecated** as of version 0.2.0 and will be removed in future versions.
#' Live births data is now integrated directly in RI datasets:
#' - [dummy_monthly_ri_data] for monthly births
#' - [dummy_yearly_ri_data] for yearly births
#'
#' @format A data frame with `r nrow(dummy_live_births)` rows and `r ncol(dummy_live_births)` columns:
#' \describe{
#'   \item{dist_code}{`[factor]` District unique identifier.}
#'   \item{year}{`[integer]` Year live births were recorded.}
#'   \item{live_births}{`[integer]` Number of live births.}
#' }
#'
#' @details
#' ## Migration guide
#' For backward compatibility, you can still use this dataset with [config_pviem()],
#' but consider updating to the new format:
#'
#' ```r
#' # Old approach (deprecated)
#' ri_data <- dummy_ri_data
#' births_data <- dummy_live_births
#'
#' # New approach (recommended)
#' ri_data <- dummy_yearly_ri_data  # includes live_births column
#' ```
#'
#' @seealso
#' [dummy_monthly_ri_data], [dummy_yearly_ri_data]
#'
#' @source Generated data (deprecated)
"dummy_live_births"
