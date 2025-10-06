#' Preprocess vaccination schedule
#'
#' Transform the vaccination schedule data frame to a format suitable for further processing.
#'
#' @param vs_info `[data.frame(1)]` A data frame containing the vaccination schedule information as defined in the [dummy_vs_info] data
#'
#' @return A data frame with preprocessed vaccination schedule as defined in [prep_dummy_vs_info] data.
#'
#' @seealso [preprocess_efficacy()]
#'
#' @export
#'
preprocess_vs_info <- function(vs_info) {
  validate_vs_info(vs_info, preprocessed = FALSE)
  vs_info %>%
    tidyr::unite("dose", c("vaccine", "dose_num"), sep = "", remove = FALSE) %>%
    mutate(
      age_unit = stringr::str_to_lower(age_unit),
      age = dplyr::case_when(
        age_unit == "week" ~ age / 52,
        age_unit == "month" ~ age / 12,
        TRUE ~ age
      )
    ) %>%
    select(vaccine, dose, age)
}
