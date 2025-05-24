#' Redistribute extra doses to neighboring districts for a given year.
#'
#' @param districts A vector of district codes.
#' @param focus_year The year of interest.
#' @param focus_dose A numeric vector representing the number of babies who received the focus dose in each district.
#' @param previous_dose A numeric vector representing the number of babies who received the dose prior to the focus
#' dose in each district.
#' @param focus_dose_name The name of the focus dose (used for reference and messaging).
#' @param neighbors A list of neighbor lists per level for each district.
#' @param max_level The maximum neighbor level to consider during redistribution.
#' @param quiet Logical; if TRUE, suppresses warnings during redistribution.
#'
#' @return A numeric vector of redistributed dose values for the focus year across all districts.
#'
#' @details
#' This function redistributes surplus (extra) doses for a given year based on neighboring district availability.
#' Extra doses are computed as `extra_doses = focus_dose - previous_dose`. Districts with extra doses attempt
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
#' @noRd
#'
redistribute_dose_year <- function(districts, focus_year, focus_dose, previous_dose, focus_dose_name,
                                   neighbors, max_level, quiet = TRUE) {
  # initial_dose <- focus_dose
  extra_doses <- focus_dose - previous_dose
  donors <- which(extra_doses > 0)

  early_stop <- FALSE
  for (level in 1:max_level) {
    for (focus_donor in donors) {
      focus_district <- districts[focus_donor]
      doses_to_move <- extra_doses[focus_donor]
      receivers <- which(extra_doses < 0)
      if (length(receivers) == 0) {
        early_stop <- TRUE
        if (!quiet)
          warning(sprintf("No districts to receive %g extra %s doses from %s in %g.\n\n",
                          round(doses_to_move), focus_dose_name, focus_district, focus_year), call. = FALSE)
        break
      }

      neighbors_ <- neighbors[[focus_district]]
      n_depth = min(length(neighbors_), max_level)
      focus_neighbors <- districts[receivers] |>
        intersect(neighbors_[[level]]) |>
        match(districts)

      if (length(focus_neighbors) == 0) {
        if (level == n_depth) {
          if (!quiet)
            warning(sprintf("No districts up to level %g to receive %g extra %s doses from %s in %g.\n\n",
                            level, round(doses_to_move), focus_dose_name, focus_district, focus_year), call. = FALSE)
        }
        next
      }

      # Redistribute doses proportionally
      prop_receive <- extra_doses[focus_neighbors] / sum(extra_doses[focus_neighbors])
      doses_receive <- pmin(prop_receive * doses_to_move, -extra_doses[focus_neighbors]) |> round()
      focus_dose[focus_neighbors] <- focus_dose[focus_neighbors] + doses_receive
      focus_dose[focus_donor] <- focus_dose[focus_donor] - sum(doses_receive)
      extra_doses <- focus_dose - previous_dose
    }
    if (early_stop || length(donors) == 0)
      break

    donors <- which(extra_doses > 0)
  }

  # #-- Ensure dose consistency - TODO: Remove it later at the end
  # if (abs(sum(focus_dose) - sum(initial_dose)) >= 1) {
  # 	stop(glue::glue("Error: Doses lost during redistribution! {sum(focus_dose) - sum(initial_dose)}"))
  # }
  # #------
  # Chunk out extra doses
  focus_dose[donors] <- previous_dose[donors]
  focus_dose
}

#' Redistribute extra doses
#'
#' Redistribute extra doses across all years and districts based on surplus doses.
#'
#' @inheritParams commonParams
#' @param all_doses A data frame containing dose information for all years and all districts as the
#' return value of [shift_doses()].
#'
#' @return A data frame with redistributed dose values. The columns are the same as in `all_doses`.
#'
#' @details
#' For each year and each specified dose, it computes the extra-doses as `extra_doses = focus_dose - reference_dose`.
#' These extra doses are then distributed to neighboring districts level by level:
#' - Districts with surplus doses first attempt to allocate them to their immediate (first-level) neighbors.
#' - If a neighbor cannot receive the full allocated share (e.g., the number of babies is insufficient), the maximum
#'   feasible number of doses is assigned, and the remaining surplus is carried forward to the next neighbor level.
#'
#' For each year and each vaccine dose, the redistribution process continues until one of the following conditions is met:
#'   1. All extra doses have been redistributed.
#'   2. No districts have remaining extra doses.
#'   3. No eligible recipient districts are available.
#'   4. The maximum neighbor level has been reached.
#'
#' @export
#'
redistribute_extra_doses <- function(all_doses, neighbors, max_level, rd_pair_ref = c("birth", "previous"),
                                     rd_assumption = c("neighbor", "discard", "scale"), quiet = TRUE) {
  dose_cols <- names(all_doses)
  dose_cols <- dose_cols[grep(patterns$dose_id, dose_cols, perl = TRUE)]
  doses_pair <- dose_cols |>
    get_rd_pairs(rd_pair_ref = match.arg(rd_pair_ref)) # To be in desc order if I want to red and/or discard or not
  rd_assumption <- match.arg(rd_assumption)

  if (rd_assumption == "neighbor") {
    all_doses %>%
      dplyr::group_by(year) %>%
      dplyr::group_modify(~ {
        for (dose in names(doses_pair))
          .x[dose] <- redistribute_dose_year(
            districts = .x$dist_code,
            focus_year = .y,
            focus_dose = .x[[dose]],
            previous_dose = .x[[doses_pair[[dose]]]],
            focus_dose_name = dose,
            neighbors = neighbors,
            max_level = max_level,
            quiet = quiet
          )
        .x
      }) %>%
      dplyr::ungroup()
  } else if (rd_assumption == "discard") {
    all_doses %>%
      # tidyr::pivot_longer(tidyr::all_of(dose_cols), names_to = "dose", values_to = "doses") %>%
      # dplyr::group_by(dist_code, year) %>%
      # dplyr::mutate(doses = min(doses, live_births)) %>%
      dplyr::group_by(dist_code, year) %>%
      dplyr::group_modify(~ {
        for (dose in names(doses_pair))
          .x[dose] <- min(.x[dose], .x[[doses_pair[[dose]]]])
        .x
      }) %>%
      dplyr::ungroup()
  } else { #if (rd_assumption == "scale") {
    all_doses %>%
      tidyr::pivot_longer(tidyr::all_of(dose_cols), names_to = "dose", values_to = "doses") %>%
      dplyr::group_by(dist_code, year) %>%
      dplyr::mutate(live_births = max(doses, live_births)) %>%
      tidyr::pivot_wider(names_from = dose, values_from = doses) %>%
      # dplyr::group_by(dist_code, year) %>%
      # dplyr::group_modify(~ {
      #   for (dose in names(doses_pair))
      #     .x[[doses_pair[[dose]]]] <- max(.x[dose], .x[[doses_pair[[dose]]]])
      #   .x
      # }) %>%
      dplyr::ungroup()
  }
}
