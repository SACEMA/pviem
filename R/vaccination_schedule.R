#' Preprocess vaccination schedule
#'
#' Transform the vaccination schedule data frame to a format suitable for further processing.
#'
#' @param vs_info A data frame containing the vaccination schedule information as defined in the [dummy_vs] data
#'
#' @return A data frame with preprocessed vaccination schedule as defined in [preprocessed_dummy_vs] data.
#'
#' @export
#'
preprocess_vs <- function(vs_info) {
  vs_info %>%
    tidyr::unite("dose", c("vaccine", "dose_num"), sep = "", remove = FALSE) %>%
    arrange(age) %>%
    mutate(
      vaccine = forcats::fct(vaccine),
      age_unit = stringr::str_to_lower(age_unit),
      age = dplyr::case_when(
        age_unit == "week"  ~ age / 52,
        age_unit == "month" ~ age / 12,
        age_unit == "year"  ~ age
        TRUE ~ stop("valid units for age are 'week', 'month', and 'year'")
      )
    ) %>%
    arrange(vaccine, age) %>%
    select(vaccine, dose, age)
}
