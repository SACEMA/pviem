#' Preprocess vaccination schedule
#'
#' Transform the vaccination schedule data frame to a format suitable for further processing
#' and convert the age to years.
#'
#' @param vs_info `[data.frame]` A data frame containing the vaccination schedule information
#' as defined in the [dummy_vs_info] data.
#'
#' @return `[data.frame]` A data frame with preprocessed vaccination schedule as defined in
#' [prep_dummy_vs_info] data.
#'
#' @seealso [preprocess_efficacy()]
#'
#' @export
#'
preprocess_vs_info <- function(vs_info) {
  validate_vs_info(vs_info, preprocessed = FALSE)
  to_dt(vs_info, copy = TRUE)[, age_unit := tolower(age_unit)][, .(
    vaccine,
    dose = paste0(vaccine, dose_num),
    age = data.table::fcase(
      age_unit == "week"  , age / 52 ,
      age_unit == "month" , age / 12 ,
      default = age
    )
  )]
}
