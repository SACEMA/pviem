#' Preprocess vaccination schedule
#'
#' Transform the vaccination schedule data frame to a format suitable for further processing.
#'
#' @param vs_info A data frame containing the vaccination schedule information.
#'  It is expected to contain the following columns:
#'  - `vaccine`: The vaccine which should be "IPV" or "OPV".
#'  - `dose_num`: The number of each dose of a given vaccine. Should be an integer.
#'  - `age`: The age at which the dose number is given. Should be a numeric value.
#'  - `age_unit`: The unit of age, either "week", "month", or "year".
#'
#' @return A data frame with preprocessed vaccination schedule. It will contain the following columns:
#'  - `vaccine`: As described above.
#'  - `dose`: The concatenation of `vaccine` and `dose_num` (e.g., "OPV1", "IPV2").
#'  - `age`: The age at which the dose is given, converted to months.
#'
#' @export
#'
preprocess_vs <- function(vs_info) {
  vs_info %>%
    tidyr::unite("dose", c("vaccine", "dose_num"), sep = "", remove = FALSE) %>%
    arrange(age) %>%
    mutate(
      vaccine = forcats::fct(vaccine),
      age = dplyr::case_when(
        age_unit == "week" ~ age / 52 * 12,
        age_unit == "year" ~ age * 12,
        TRUE ~ age
      )
    ) %>%
    arrange(vaccine, age) %>%
    select(vaccine, dose, age)
}
