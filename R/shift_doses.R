#' Calculate shift proportions
#'
#' Compute the proportions of doses to be shifted based on the vaccination schedule and the birth distribution
#' to accommodate the birth cohort.
#'
#' @inheritParams commonParams
#'
#' @return A data frame containing the shift proportions for each vaccine and dose in each district. The columns are:
#' - `dist_code`: Type character representing each district unique identifier (code).
#' - `vaccine`: Type character representing the vaccine name.
#' - `dose`: Type character representing for each vaccine, the dose identifier (e.g., "OPV1", "IPV2").
#' - `shift_prop`: Type numeric representing the proportion of the dose to be shifted to accommodate the birth cohort.
#'
#' The shift proportion is calculated based on the age and the birth distribution. When the birth is uniformly
#' distributed across the 12 months of a year, `shift_prop` is the proportion of that age in a year. For instance,
#' if a dose is given at 6 months of age, the shift proportion will be 0.5 (6 months / 12 months) and then half of the
#' babies who has received that dose are more likely to be born in the second half of the previous year. Tha's why this
#' half of the doses is shifted to the previous year.
#'
#' @note
#' The districts unique identifier parameter (`dist_codes`) is required when `birth_distro` is not provided in order to compute
#' the uniform birth distribution across the 12 months of a year for each district.
#'
#' @export
#'
compute_shift_prop <- function(vs_info, dist_codes = NULL, birth_distro = NULL) {
  if (is.null(dist_codes) & is.null(birth_distro))
    stop("Either dist_codes or birth_distro must be provided.")
  if (is.null(birth_distro)) {
    birth_distro <- dist_codes %>%
      purrr::map(\(dist_code) {
        dplyr::tibble(dist_code = dist_code, month = 1:12, birth_prop = 1 / 12)
      }) %>%
      purrr::list_rbind()
  } else {
    birth_distro <- birth_distro %>%
      group_by(dist_code) %>%
      arrange(month, .by_group = TRUE)
  }

  birth_distro %>%
    group_by(dist_code) %>%
    group_modify(~ {
      bd <- .x
      vs_info %>%
        mutate(
          year_portion = floor(age), # age is in year
          month_portion = (age - year_portion) * 12,
          n_months = floor(month_portion),
          remainder = month_portion - n_months
        ) %>%
        group_by(vaccine, dose) %>%
        group_modify(~ {
          .x %>%
            mutate( # Number of complete years + prop to shift for the incomplete
              shift_prop = year_portion + sum(c(
                utils::tail(bd$birth_prop, n_months),
                bd$birth_prop[12-n_months] * remainder
              ))
            )
        }) %>%
        ungroup() %>%
        arrange(vaccine, age) %>%
        select(vaccine, dose, shift_prop)
    }) %>%
    ungroup() %>%
    select(dist_code, vaccine, dose, shift_prop)
}

#' Shift doses to match birth cohort
#'
#' Shift doses to match birth cohort based on the vaccination schedule
#'
#'@inheritParams commonParams
#' @param doses A vector of doses of a specific vaccine given to babies in a given district. Each element
#' corresponds to a specific year. The values are assumed to be in the ascending order of the year.
#' @param prop A vector of dose proportions to shift as described in the `shift_prop` column of [compute_shift_prop()]
#' returned value.
#'
#' @return A vector of shifted doses.
#'
shift_dose = function(doses, prop, shift_mode = c("full", "partial", "random")) {
  shift_mode <- match.arg(shift_mode)
  n <- length(doses)
  if (shift_mode %in% c("full", "partial")) {
    m <- floor(prop[1])
    prop <- prop[1] - m
    doses <- c(utils::tail(doses, n - m), rep(0, m))
    if (shift_mode == "full")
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
#' @export
#'
shift_doses <- function(booted_doses, shift_prop_df, shift_mode) {
  # vax_patt <- shift_prop_df$vaccine |> unique() |> paste(collapse = "|")
  dose_ids <- shift_prop_df$dose |> unique()
  booted_doses %>%
    # pivot_longer(matches(vax_patt, perl = TRUE), names_to = "dose", values_to = "doses") %>%
    pivot_longer(tidyr::all_of(dose_ids), names_to = "dose", values_to = "doses") %>%
    left_join(shift_prop_df, by = c("dist_code", "dose")) %>%
    group_by(dist_code, vaccine, dose) %>%
    arrange(year, .by_group = TRUE) %>%
    group_modify(~ {
      .x %>%
        mutate(doses = round(shift_dose(doses, shift_prop, shift_mode = shift_mode)))
    }) %>%
    ungroup() %>%
    select(dist_code, year, dose, doses, live_births) %>%
    pivot_wider(names_from = dose, values_from = doses)
}
