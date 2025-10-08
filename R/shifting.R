#' Shift doses to match birth cohort
#'
#' Shift doses based on the vaccination schedule to match the birth cohort.
#'
#' @inheritParams commonParams
#'
#' @return A data frame containing the shifted doses. The columns are the same as the input `ri_data`.
#'
#' @note
#' Ideally, 'ri_data' should be the output of [impute_missing_doses()]. However, if there is no
#' missing value, it is unnecessary but make sure it contains 'live_births' column.
#'
#' @seealso [compute_shift_prop()], [impute_missing_doses()], [handle_extra_doses()], [compute_immunity_sample()],
#' [validate_ri_data()]
#'
#' @export
#'
shift_doses <- function(ri_data, shift_prop, shift_mode = "full") {
  shift_mode <- match.arg(shift_mode, choices = .shift_mode_options)

  dose_cols <- names(ri_data) %//% .non_dose_cols
  ri_data %>%
    # pivot_longer(matches(vax_patt, perl = TRUE), names_to = "dose", values_to = "doses") %>%
    pivot_longer(dplyr::all_of(dose_cols), names_to = "dose", values_to = "doses") %>%
    left_join(shift_prop, by = c("dist_code", "dose")) %>%
    group_by(dist_code, vaccine, dose) %>%
    arrange(year, .by_group = TRUE) %>%
    group_modify(
      ~ {
        .x %>%
          mutate(doses = round(shift_dose(doses, prop, shift_mode = shift_mode)))
      }
    ) %>%
    ungroup() %>%
    select(dist_code, year, dose, doses, live_births) %>%
    pivot_wider(names_from = dose, values_from = doses)
}


#' Shift doses to match birth cohort
#'
#' Shift doses to match birth cohort based on the vaccination schedule
#'
#' @inheritParams commonParams
#' @param doses `[numeric]` A vector of doses of a specific vaccine given to babies in a given district. Each element
#' corresponds to a specific year. The values are assumed to be in the ascending order of the year.
#' @param prop `[numeric]` A vector of dose proportions to shift. It corresponds to `prop` column of the return data
#' of [compute_shift_prop()].
#'
#' @return A vector of shifted doses.
#'
#' @keywords internal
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
#' - `prop`: Type numeric representing the proportion of the dose to be shifted to accommodate the birth cohort.
#'
#' The shift proportion is calculated based on the age and the birth distribution. When the birth is uniformly
#' distributed across the 12 months of a year, `prop` is the proportion of that age in a year. For instance,
#' if a dose is given at 6 months of age, the shift proportion will be 0.5 (6 months / 12 months) and then half of the
#' babies who has received that dose are more likely to be born in the second half of the previous year. That's why this
#' half of the doses is shifted to the previous year.
#'
#' @note
#' The districts unique identifier parameter (`dist_codes`) is required when `birth_seasonality` is not provided in order to compute
#' the uniform birth distribution across the 12 months of a year for each district.
#'
#' @export
#'
compute_shift_prop <- function(
  vs_info,
  dist_codes = NULL,
  birth_distro = deprecated(),
  birth_seasonality = NULL
) {
  if (lifecycle::is_present(birth_distro)) {
    lifecycle::deprecate_warn("0.0.0", "compute_shift_prop(birth_distro)", "compute_shift_prop(birth_seasonality)")
    birth_seasonality <- birth_distro %>%
      dplyr::rename(births = birth_prop)
  }
  if (is.null(dist_codes) & is.null(birth_seasonality)) {
    stop(abort_bad_arg(
      arg = "either dist_codes or birth_seasonality",
      must = "be provided"
    ))
  }

  if (is.null(birth_seasonality)) {
    shift_props <- tidyr::expand_grid(dist_code = dist_codes, vs_info) %>%
      dplyr::rename(prop = age)
  } else {
    shift_props <- birth_seasonality %>%
      group_by(dist_code) %>%
      arrange(month, .by_group = TRUE) %>%
      mutate(birth_prop = births / sum(births)) %>%
      group_modify(
        ~ {
          props <- floor(vs_info$age) # Number of complete years
          rr <- (vs_info$age - props) * 12 # Remaining months to shift
          r <- floor(rr) # Complete months to shift
          rr <- rr - r # Remaining fraction of month to shift
          r <- 12 - r # Convert to month index (1 to 12)
          for (i in seq_len(nrow(vs_info))) {
            if (r[i] < 12) {
              props[i] <- props[i] + sum(.x$birth_prop[(r[i] + 1):12]) + .x$birth_prop[r[i]] * rr[i]
            }
          }
          vs_info %>%
            mutate(prop = props)
        }
      ) %>%
      ungroup()
  }
  shift_props %>%
    select(dist_code, vaccine, dose, prop)
}
