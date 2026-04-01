#' @title Handle extra doses
#' @description Manage extra doses across all years and districts based on surplus doses.
#'
#' @inheritParams commonParams
#' @param in_place `[logical(1)]` If TRUE, modifies the `ri_data` input data in place if it is a data.table object.
#' If FALSE (default), modifies its copy.
#'
#' @return A data frame with extra doses handled. The columns are the same as the input `ri_data`.
#'
#' @details
#' For each year and each specified dose, it computes the extra-doses as `extra_doses = focus_dose - birth_cohort` with
#' `birth_cohort`, a numeric vector representing the number of babies born in a specific year (birth cohort) and district.
#'
#' The function handles extra doses based on the specified `hed_assumption`:
#' * For `hed_assumption = "redistribute"`, this function redistributes extra doses based to neighboring districts. To do that,
#'  extra doses are distributed to neighboring districts level by level:
#'   - Districts with surplus doses first attempt to allocate them to their immediate (first-level) neighbors.
#'   - If a neighbor cannot receive the full allocated share (e.g., the number of babies is insufficient), the maximum
#'   feasible number of doses is assigned, and the remaining surplus is carried forward to the next neighbor level.
#'
#'   For each year and each vaccine dose, the redistribution process continues until one of the following conditions is met:
#'   1. All extra doses have been redistributed.
#'   2. No districts have remaining extra doses.
#'   3. No eligible recipient districts are available.
#'   4. The maximum neighbor level has been reached.
#'
#'   This approach assumes the extra doses are due to migration of babies from neighboring districts.
#'
#' * For `hed_assumption = "discard"`, this function discards extra doses that exceed for each district and year. This
#' assumes that the reported doses are accurate and live birth data may be overestimated.
#'
#' * For `hed_assumption = "scale"`, this function scales the number of live births to match the maximum number of doses
#' across all vaccine doses for each district and year. This assumes that the reported doses are accurate and live birth
#' data may be underestimated.
#'
#' @example inst/examples/extra_doses.R
#'
#' @seealso [shift_doses()], [compute_immunity()], [compute_immunity_sample()], [get_neighbors()], [validate_ri_data()]
#'
#' @export
#'
handle_extra_doses <- function(
  ri_data,
  neighbors = NULL,
  max_level = 1,
  hed_assumption = "redistribute",
  quiet = TRUE,
  in_place = FALSE
) {
  hed_assumption <- match.arg(hed_assumption, choices = pviem_env$HED_ASSUMPTIONS)

  if (hed_assumption == "redistribute" && !is.list(neighbors)) {
    abort_bad_arg(
      arg = 'neighbors',
      must = 'be a list of neighborhood by level per district',
      not = neighbors
    )
  }

  dose_cols <- names(ri_data) %//% pviem_env$col_map$non_dose_cols
  ri_data <- to_dt(ri_data, copy = !in_place, in_place = in_place)

  if (hed_assumption == "redistribute") {
    if (getOption("pviem.shuffle", default = TRUE)) {
      ri_data <- ri_data[sample(nrow(ri_data))]
    }
    ri_data[,
      (dose_cols) := lapply(dose_cols, \(dose) {
        redistribute_extra_doses_per_time(
          admin_units = .join_admin_cols(.SD),
          focus_time = .BY,
          focus_dose = .SD[, dose, with = FALSE], # Too be able to retrieve the dose name
          birth_cohort = .SD[[pviem_env$col_map$birth]],
          neighbors = neighbors,
          max_level = max_level,
          quiet = quiet
        )
      }),
      by = c(pviem_env$col_map$time)
    ] #[]
  } else if (hed_assumption == "discard") {
    ri_data[,
      (dose_cols) := lapply(dose_cols, \(dose) pmin(.SD[[dose]], .SD[[pviem_env$col_map$birth]])),
      .SDcols = c(dose_cols, pviem_env$col_map$birth)
    ] #[]
  } else if (hed_assumption == "scale") {
    ri_data[, (pviem_env$col_map$birth) := do.call(pmax, .SD), .SDcols = c(dose_cols, pviem_env$col_map$birth)] #[]
  } else {
    abort_bad_arg(
      arg = 'hed_assumption',
      must = sprintf(
        "be one of '%s'; not '%s'",
        paste(pviem_env$HED_ASSUMPTIONS, collapse = "', '"),
        hed_assumption
      )
    )
  }
  ri_data
}


#' Redistribute extra doses to neighboring districts for a given year.
#'
#' @inheritParams commonParams
#' @param admin_units `[character]` A character vector of administrative unit identifiers corresponding
#' to the order of the `focus_dose` and `birth_cohort` vectors.
#' @param focus_time `[numeric | list<numeric(1)>]` A numeric vector/list representing the time point
#' (year or year-month) for which to redistribute extra doses.
#' @param focus_dose `[dose = numeric]` A named numeric sequence representing the number of children
#' who received the focus dose (which is the name) in each administrative unit for the focus time.
#' @param birth_cohort `[numeric]` A numeric vector representing the number of babies born in a
#' specific year (birth cohort) and district.
#'
#' @return A numeric vector of redistributed dose values for the focus year across all districts.
#'
#' @details
#' This function redistributes surplus (extra) doses for a given year based on neighboring district availability.
#' Extra doses are computed as `extra_doses = focus_dose - birth_cohort`. Districts with extra doses attempt
#' to distribute them to their neighbors level by level:
#' - Redistribution is proportional to the number of eligible babies in the neighboring districts.
#' - If a neighbor cannot receive the full proportional allocation (e.g., due to limited eligible population),
#'   it receives the maximum it can accommodate, and any remaining doses are passed to the next level neighbors.
#'
#' Redistribution continues until one of the following conditions is met:
#' 1. All extra doses have been successfully redistributed.
#' 2. No districts remain with extra doses.
#' 3. No eligible recipient districts remain.
#' 4. The maximum neighbor level has been reached.
#'
redistribute_extra_doses_per_time <- function(
  admin_units,
  focus_time,
  focus_dose,
  birth_cohort,
  neighbors,
  max_level,
  quiet = TRUE
) {
  focus_dose_name <- names(focus_dose)
  focus_dose <- focus_dose[[focus_dose_name]]
  initial_dose_sum <- if (!quiet) sum(focus_dose)
  extra_doses <- focus_dose - birth_cohort
  donors <- which(extra_doses > 0)

  early_stop <- FALSE
  level <- 1
  max_level <- min(max(lengths(neighbors)), max_level) # If max_level is greater than
  # the maximum possible level, we will just go to the maximum possible level which
  # is the maximum length of neighbors across districts. This is to avoid unnecessary
  # iterations when the specified max_level cannot be reached for any district.
  while (level <= max_level) {
    for (focus_donor in donors) {
      focus_district <- admin_units[focus_donor]
      neighbors_ <- neighbors[[focus_district]]
      if (level > length(neighbors_)) {
        next
      }
      doses_to_move <- extra_doses[focus_donor]
      receivers <- which(extra_doses < 0)
      if (length(receivers) == 0) {
        early_stop <- TRUE
        break
      }

      focus_neighbors <- (admin_units[receivers] %n% neighbors_[[level]]) |>
        match(admin_units)

      if (length(focus_neighbors) == 0) {
        next
      }

      # Redistribute doses proportionally
      prop_receive <- extra_doses[focus_neighbors] / sum(extra_doses[focus_neighbors])
      doses_receive <- pmin(prop_receive * doses_to_move, -extra_doses[focus_neighbors]) |> round()
      focus_dose[focus_neighbors] <- focus_dose[focus_neighbors] + doses_receive
      focus_dose[focus_donor] <- focus_dose[focus_donor] - sum(doses_receive)
      extra_doses <- focus_dose - birth_cohort
    }
    if (early_stop || length(donors) == 0) {
      break
    }

    donors <- which(extra_doses > 0)
    level <- level + 1
  }

  # #-- Ensure dose consistency - TODO: Remove it later at the end
  # if (abs(sum(focus_dose) - sum(initial_dose)) >= 1) {
  # 	stop(glue::glue("Error: Doses lost during redistribution! {sum(focus_dose) - sum(initial_dose)}"))
  # }
  # #------

  # Discard extra doses at the end if necessary
  focus_dose[donors] <- birth_cohort[donors]

  #-- Warning on dose lost
  if (!quiet) {
    nb_dose_lost <- abs(sum(focus_dose) - initial_dose_sum)
    if (nb_dose_lost >= 1) {
      rlang::warn(
        'pviem_dose_lost_warn',
        message = c(
          "Dose lost:",
          sprintf(
            "%g %s doses have been lost during redistribution as neighboring districts up to %g level are full for %s birth cohort.",
            nb_dose_lost,
            focus_dose_name,
            max_level,
            paste(focus_time, collapse = "-")
          )
        ),
        max_level = max_level
      )
    }
  }
  #------

  focus_dose
}
