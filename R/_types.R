#' @param vs_info `[data.frame]` The vaccination schedule table preprocessed with [preprocess_vs_info()] which is
#' structured as [prep_dummy_vs_info]. [dummy_vs_info] defines the structure of the raw format before preprocessing.
#'
#' @param efficacy `[data.frame]` Vaccine doses efficacy estimates table preprocessed with [preprocess_efficacy()]
#' which is structured as [prep_dummy_efficacy]. [efficacy_default] defines the structure of the raw format before
#' preprocessing.
#'
#' @param ... Forces optional arguments to be passed by name and allows for future extensions without breaking existing
#' code. Must be empty.
#'
#' @param per_imm_type `[logical(1)]` If TRUE (default), computes immunity per immunity type. If FALSE,
#' computes immunity per vaccine.
#'
#' @param doses_ratio `[data.frame]` `r lifecycle::badge("deprecated")` This argument is deprecated as of version
#' 0.2.0 and will be removed in future versions. Ratios are now computed internally within the imputation functions
#' ([impute_missing_doses()]), so there is no need to compute them separately and pass them as an argument.
#'
#' @param live_births `[data.frame]` `r lifecycle::badge("deprecated")` Number of babies born in a given admin unit
#' in a given year. This argument is deprecated as of version 0.2.0. Please include the live births data in the
#' routine immunization data (`ri_data`) instead with its column named according to `birth` argument in [config_pviem()].
#'
#' @name commonParams
NULL

#' @param vs_info `[data.frame]` The raw vaccination schedule table which is structured as [dummy_vs_info].
#'
#' @name paramVSRaw
NULL
#' @param vs_info `[data.frame]` The raw vaccination schedule table which is structured as [dummy_vs_info]
#' or the preprocessed table when applying [preprocess_vs_info()] to the raw table, structured as
#' [prep_dummy_vs_info].
#'
#' @name paramVSAny
NULL

#' @param ri_data `[data.frame]` Routine immunization data as required by [impute_missing_doses()]. This data
#' must not contain missing values and must conform to the structure expected by [impute_missing_doses()].
#' @param sample_pair As defined in [impute_missing_doses()].
#' @param imputation_mode As defined in [impute_missing_doses()].
#' @param sample_mode As defined in [impute_missing_doses()].
#' @param bandwidth As defined in [impute_missing_doses()].
#' @param zero.rm As defined in [impute_missing_doses()].
#' @param .sampler_args As defined in [impute_missing_doses()].
#'
#' @name commonParamsImpute
NULL

#' @param shift_prop As defined in [shift_doses()].
#' @param shift_mode As defined in [shift_doses()].
#' @param birth_seasonality As defined in [shift_doses()].
#'
#' @name commonParamsShift
NULL

#' @param neighbors As defined in [handle_extra_doses()].
#' @param hed_assumption As defined in [handle_extra_doses()].
#' @param max_level As defined in [handle_extra_doses()].
#' @param quiet As defined in [handle_extra_doses()].
#'
#' @name commonParamsHED
NULL

#' @param dd_assumption As defined in [compute_immunity()].
#' @param vax_imm_type As defined in [compute_immunity_by_type()].
#' @param rho As defined in [compute_immunity_by_type()].
#'
#' @name commonParamsComputeImmunity
NULL
