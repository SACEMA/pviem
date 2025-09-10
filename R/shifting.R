#' Shift doses to match birth cohort
#'
#' Shift doses based on the vaccination schedule to match the birth cohort.
#'
#' @inheritParams commonParams
#' @param booted_doses A data frame containing bootstrapped doses as the return value of [impute_missing_doses()].
#'
#' @return A data frame containing the shifted doses. The columns are the same as in `booted_doses`.
#'
#' @export
#'
shift_doses <- function(booted_doses, shift_prop_df, shift_mode = "full") {
  shift_mode <- match.arg(shift_mode, choices = shift_mode_options)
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
shift_dose <- function(doses, prop, shift_mode = 'full') {
  n <- length(doses)
  result <- numeric(n)
  is_full_mode <- shift_mode == 'full'

  int_parts <- floor(prop)
  frac_parts <- if (is_full_mode) prop - int_parts else rep(0, n)

  for (i in seq_len(n)) {
    targ_pos <- i - int_parts[i]

    if (targ_pos >= 1) {
      if (is_full_mode) {
        result[targ_pos] <- result[targ_pos] + doses[i] * (1 - frac_parts[i])
        if (targ_pos > 1) {
          result[targ_pos - 1] <- result[targ_pos - 1] + doses[i] * frac_parts[i]
        }
      } else {
        result[targ_pos] <- result[targ_pos] + doses[i]
      }
    }
  }
  result
}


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
#' babies who has received that dose are more likely to be born in the second half of the previous year. That's why this
#' half of the doses is shifted to the previous year.
#'
#' @note
#' The districts unique identifier parameter (`dist_codes`) is required when `birth_distro` is not provided in order to compute
#' the uniform birth distribution across the 12 months of a year for each district.
#'
#' @export
#'
compute_shift_prop <- function(vs_info, dist_codes = NULL, birth_distro = lifecycle::deprecated(), monthly_births = NULL) {
  if (lifecycle::is_present(birth_distro)) {
    lifecycle::deprecate_warn("0.0.0", "compute_shift_prop(birth_distro)", "compute_shift_prop(monthly_births)")
    monthly_births <- birth_distro %>%
      dplyr::rename(births = birth_prop)
  }
  if (is.null(dist_codes) & is.null(monthly_births)) {
    stop(abort_bad_arg(
      arg = "either dist_codes or monthly_births",
      must = "be provided"
    ))
  }

  if (is.null(monthly_births)) {
    shift_props <- tidyr::expand_grid(dist_code = dist_codes, vs_info) %>%
      dplyr::rename(shift_prop = age)
  } else {
    shift_props <- monthly_births %>%
      group_by(dist_code) %>%
      arrange(month, .by_group = TRUE) %>%
      mutate(birth_prop = births / sum(births)) %>%
      group_modify(~ {
        props <- floor(vs_info$age) # Number of complete years
        rr    <- (vs_info$age - props) * 12 # Remaining months to shift
        r     <- floor(rr) # Complete months to shift
        rr    <- rr - r # Remaining fraction of month to shift
        r     <- 12 - r # Convert to month index (1 to 12)
        for (i in seq_len(nrow(vs_info))) {
          if (r[i] < 12) {
            props[i] <- props[i] + sum(.x$birth_prop[(r[i]+1):12]) + .x$birth_prop[r[i]] * rr[i]
          }
        }
        vs_info %>%
          mutate(shift_prop = props)
      }) %>%
      ungroup()
  }
  shift_props %>%
    select(dist_code, vaccine, dose, shift_prop)
}
