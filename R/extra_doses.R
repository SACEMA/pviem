#' Handle extra doses
#'
#' Manage extra doses across all years and districts based on surplus doses.
#'
#' @inheritParams commonParams
#'
#' @return A data frame with extra doses handled. The columns are the same as the input `doses_data`.
#'
#' @details
#' For each year and each specified dose, it computes the extra-doses as `extra_doses = focus_dose - previous_dose`.
#' `previous_dose` is either the live births or the previous dose depending on the `hed_pair_ref` argument.
#'
#' The function handles extra doses based on the specified `hed_assumption`:
#' * For `hed_assumption = "redistribute"`, this function redistributes extra doses based to neighboring districts. To do that,
#'  extra doses are distributed to neighboring districts level by level:
#'  - Districts with surplus doses first attempt to allocate them to their immediate (first-level) neighbors.
#'  - If a neighbor cannot receive the full allocated share (e.g., the number of babies is insufficient), the maximum
#'    feasible number of doses is assigned, and the remaining surplus is carried forward to the next neighbor level.
#'
#'  For each year and each vaccine dose, the redistribution process continues until one of the following conditions is met:
#'    1. All extra doses have been redistributed.
#'    2. No districts have remaining extra doses.
#'    3. No eligible recipient districts are available.
#'    4. The maximum neighbor level has been reached.
#'
#'  This approach assumes the extra doses are due to migration of babies from neighboring districts.
#'
#' * For `hed_assumption = "discard"`, this function discards extra doses that exceed for each district and year. This
#' assumes that the reported doses are accurate and live birth data may be overestimated.
#'
#' * For `hed_assumption = "scale"`, this function scales the number of live births to match the maximum number of doses
#' across all vaccine doses for each district and year. This assumes that the reported doses are accurate and live birth
#' data may be underestimated.
#'
#' @export
#'
handle_extra_doses <- function(
  doses_data,
  neighbors,
  max_level,
  hed_pair_ref = "birth",
  hed_assumption = "redistribute",
  quiet = TRUE
) {
  hed_pair_ref <- match.arg(hed_pair_ref, choices = hed_pair_ref_options)
  hed_assumption <- match.arg(hed_assumption, choices = hed_assumption_options)

  dose_cols <- names(doses_data)
  dose_cols <- dose_cols[grep(patterns$dose_id, dose_cols, perl = TRUE)]
  doses_pair <- dose_cols |>
    get_hed_pairs(hed_pair_ref = match.arg(hed_pair_ref)) # To be in desc order if I want to redist and/or discard or not
  hed_assumption <- match.arg(hed_assumption)

  if (hed_assumption == "redistribute") {
    doses_data %>%
      group_by(year) %>%
      group_modify(
        ~ {
          for (dose in names(doses_pair)) {
            .x[dose] <- redistribute_extra_doses_year(
              dist_codes = .x$dist_code,
              focus_year = .y,
              focus_dose = .x[[dose]],
              previous_dose = .x[[doses_pair[[dose]]]],
              focus_dose_name = dose,
              neighbors = neighbors,
              max_level = max_level,
              quiet = quiet
            )
          }
          .x
        }
      ) %>%
      ungroup()
  } else if (hed_assumption == "discard") {
    doses_data %>%
      # tidyr::pivot_longer(tidyr::all_of(dose_cols), names_to = "dose", values_to = "doses") %>%
      # group_by(dist_code, year) %>%
      # mutate(doses = min(doses, live_births)) %>%
      group_by(dist_code, year) %>%
      group_modify(
        ~ {
          for (dose in names(doses_pair)) {
            .x[dose] <- min(.x[dose], .x[[doses_pair[[dose]]]])
          }
          .x
        }
      ) %>%
      ungroup()
  } else if (hed_assumption == "scale") {
    doses_data %>%
      tidyr::pivot_longer(tidyr::all_of(dose_cols), names_to = "dose", values_to = "doses") %>%
      group_by(dist_code, year) %>%
      mutate(live_births = max(doses, live_births)) %>%
      tidyr::pivot_wider(names_from = dose, values_from = doses) %>%
      # group_by(dist_code, year) %>%
      # group_modify(~ {
      #   for (dose in names(doses_pair))
      #     .x[[doses_pair[[dose]]]] <- max(.x[dose], .x[[doses_pair[[dose]]]])
      #   .x
      # }) %>%
      ungroup()
  } else {
    stop(sprintf("Unknown handling extra dose assumption %s.", hed_assumption))
  }
}


#' Redistribute extra doses to neighboring districts for a given year.
#'
#' @inheritParams commonParams
#' @param focus_year The year of interest.
#' @param focus_dose A numeric vector representing the number of babies who received the focus dose in each district.
#' @param previous_dose A numeric vector representing the number of babies who received the dose prior to the focus
#' dose in each district.
#' @param focus_dose_name The name of the focus dose (used for reference and messaging).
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
redistribute_extra_doses_year <- function(
  dist_codes,
  focus_year,
  focus_dose,
  previous_dose,
  focus_dose_name,
  neighbors,
  max_level,
  quiet = TRUE
) {
  # initial_dose <- focus_dose
  extra_doses <- focus_dose - previous_dose
  donors <- which(extra_doses > 0)

  early_stop <- FALSE
  for (level in 1:max_level) {
    for (focus_donor in donors) {
      focus_district <- dist_codes[focus_donor]
      doses_to_move <- extra_doses[focus_donor]
      receivers <- which(extra_doses < 0)
      if (length(receivers) == 0) {
        early_stop <- TRUE
        if (!quiet) {
          warning(
            sprintf(
              "No districts to receive %g extra %s doses from %s in %g.\n\n",
              round(doses_to_move),
              focus_dose_name,
              focus_district,
              focus_year
            ),
            call. = FALSE
          )
        }
        break
      }

      neighbors_ <- neighbors[[focus_district]]
      n_depth = min(length(neighbors_), max_level)
      focus_neighbors <- dist_codes[receivers] |>
        intersect(neighbors_[[level]]) |>
        match(dist_codes)

      if (length(focus_neighbors) == 0) {
        if (level == n_depth) {
          if (!quiet) {
            warning(
              sprintf(
                "No districts up to level %g to receive %g extra %s doses from %s in %g.\n\n",
                level,
                round(doses_to_move),
                focus_dose_name,
                focus_district,
                focus_year
              ),
              call. = FALSE
            )
          }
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
    if (early_stop || length(donors) == 0) {
      break
    }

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
