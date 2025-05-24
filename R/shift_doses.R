#' Shift doses to match birth cohort
#'
#' Shift doses to match birth cohort based on the vaccination schedule
#'
#' @param doses A vector of doses. Each element represents the number of doses given to children in a given year.
#'  The values should be in the ascending order of the year.
#' @param prop A vector of dose proportions to shift as described in the `shift_prop` column of [preprocess_vs()]
#' return value.
#' @param mode A character string indicating the shift mode. Either "full", "partial" or "random".
#'
#' @return A vector of shifted doses.
#'
#' @details
#' The function shifts the doses to match the birth cohort based on the vaccination schedule.
#' The `doses` values is assumed to be for a single year (single birth cohort).
#' The `mode` argument determines whether to shift using the full proportion ("full") or the
#' integer part of the proportion ("partial"). The "random" mode is used when the proportion
#' is not the same for all doses mainly because some randomeness is introduced in the ratio.
#'
#' @noRd
#'
shift_dose = function(doses, prop, mode = c("full", "partial", "random")) {
  mode <- match.arg(mode)
  n <- length(doses)
  if (mode %in% c("full", "partial")) {
    m <- floor(prop[1])
    prop <- prop[1] - m
    doses <- c(utils::tail(doses, n - m), rep(0, m))
    if (mode == "full")
      doses <- (1 - prop) * doses + prop * c(utils::tail(doses, -1), 0)
  } else {
    m <- floor(max(prop))
    prop <- prop - m
    doses <- c(utils::tail(doses, n - m), rep(0, m))

    forward  <- prop < 0
    backward <- !forward

    doses_b <- (1 - prop[backward]) * doses[backward] + c(utils::tail(prop[backward] * doses[backward], -1), 0)
    doses[forward]  <- (1 + prop[forward]) * doses[forward] - c(0, utils::head(prop[forward] * doses[forward], -1))
    doses[backward] <- doses_b
  }
  doses
}


#' Shift doses to match birth cohort
#'
#' Shift doses based on the vaccination schedule to match the birth cohort.
#'
#' @inheritParams commonParams
#' @param booted_doses A data frame containing bootstrapped doses as the return value of [boot_doses()].
#'
#' @return A data frame containing the shifted doses. The columns are the same as in `booted_doses`.
#'
#' @note
#' The proportion of doses to be shifted from a given year to a previous year is given by the vaccination schedule.
#' See [preprocess_vs()] for more details.
#'
#' @export
#'
shift_doses <- function(booted_doses, vs_info, shift_mode) {
  vax_patt <- vs_info$vaccine |> unique() |> paste(collapse = "|")
  booted_doses %>%
    pivot_longer(matches(vax_patt, perl = TRUE), names_to = "dose", values_to = "doses") %>%
    left_join(vs_info, by = c("dose")) %>%
    group_by(dist_code, vaccine, dose) %>%
    arrange(year, .by_group = TRUE) %>%
    group_modify(~ {
      .x %>%
        mutate(doses = round(shift_dose(doses, shift_prop, mode = shift_mode)))
    }) %>%
    ungroup() %>%
    select(dist_code, year, dose, doses, live_births) %>%
    pivot_wider(names_from = dose, values_from = doses)
}
