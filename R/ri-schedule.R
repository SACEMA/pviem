#' @title Preprocess vaccination schedule
#' @description Transform the vaccination schedule data frame to a format suitable for further
#' processing and convert the age to years.
#'
#' @param vs_info `[data.frame]` The vaccination schedule table structured as [dummy_vs_info].
#'
#' @return `[data.frame]` The vaccination schedule table structured as [prep_dummy_vs_info].
#'
#' @examples
#' dummy_vs_info
#'
#' # Doses are identified by vaccine and dose number; ages are converted to years
#' preprocess_vs_info(dummy_vs_info)
#'
#' @seealso [preprocess_efficacy()], [dummy_vs_info], [prep_dummy_vs_info],
#' [compute_immunity_samples()]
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
