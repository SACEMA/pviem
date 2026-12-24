#' @title Handle extra doses
#' @description Manage extra doses across all administrative units across all the time periods (years or months).
#'
#' @inheritParams commonParams
#' @inheritParams commonParamsImpute
#'
#' @param neighbors `[list<character(1) = list<character>>]` Named list specifying the list of neighboring
#' administrative units by level for each administrative unit in the country shapefile. It is computed using
#' [get_neighbors()].
#'
#' @param max_level `[numeric(1)]` Controls how far extra doses can be redistributed, specifying the maximum
#' neighbor distance (in levels of adjacency) to consider. For example, if `max_level = 1`, only immediate
#' neighbors are considered for redistribution. If `max_level = 2`, neighbors up to two levels away are considered.
#'
#' @param hed_assumption `['redistribute' | 'discard' | 'scale']` Indicates the assumption to use to deal with extra
#' doses. Options are:
#'  * `'redistribute'` (default): Extra doses are redistributed proportionally (based on the number of unvaccinated
#'  children) to neighboring administrative units.
#'  * `'discard'`: Extra doses are discarded if they exceed the number of live births in the birth cohort.
#'  * `'scale'`: The number of live births is increased to match the number of available doses in case it is lower,
#'  assuming that the reported doses are accurate and the live births may be underestimated.
#'
#' @param quiet `[logical(1)]` If TRUE (default), suppresses warnings during the redistribution process.
#' Otherwise, the function will print information, such as the total number of doses thrown away during the
#' redistribution when `hed_assumption = "redistribute"`.
#'
#' @param in_place `[logical(1)]` If TRUE, modifies the `ri_data` input data in place if it is a data.table object.
#' If FALSE (default), modifies its copy.
#'
#' @return A data frame with extra doses handled. The columns are the same as the input `ri_data`.
#'
#' @details
#' For each time point (year or month) and each specified dose, it computes the extra-doses as
#' `extra_doses = focus_dose - birth_cohort` with `birth_cohort`, a numeric vector representing the number of babies
#' born in a specific administrative unit and time.
#'
#' The function handles extra doses based on the specified `hed_assumption`:
#' * For `hed_assumption = "redistribute"`, this function redistributes extra doses based to neighboring administrative
#' units. To do that, extra doses are distributed to neighboring administrative units level by level:
#'   - Administrative units with surplus doses first attempt to allocate them to their immediate (first-level) neighbors.
#'   - If a neighbor cannot receive the full allocated share (e.g., the number of babies is insufficient), the maximum
#'   feasible number of doses is assigned, and the remaining surplus is carried forward to the next neighbor level.
#'
#'   For each time point and vaccine dose, the redistribution process continues until one of the following conditions is met:
#'   1. All extra doses have been redistributed.
#'   2. No administrative units have remaining extra doses.
#'   3. No eligible recipient administrative units are available.
#'   4. The maximum neighbor level has been reached.
#'
#'   This approach assumes the extra doses are due to migration of babies from neighboring administrative units.
#'
#' * For `hed_assumption = "discard"`, this function discards extra doses for each administrative unit and time. This
#' assumes that the live births are accurate and the extra doses come from over-reporting.
#'
#' * For `hed_assumption = "scale"`, this function scales the number of live births to match the maximum number of doses
#' across all vaccine doses for each administrative unit and time. This assumes that the reported doses are accurate and
#' live birth data may be underestimated.
#'
#' @examples
#' \dontshow{
#' # Save the current configuration before this example changes it.
#' # config_pviem() changes the configuration for the whole R session, so an
#' # example must give the user back the configuration they had before it ran.
#' .old_config <- get_pviem_config()
#' }
#' # Map the administrative columns of the bundled datasets
#' config_pviem(admin = c("prov_code", "dist_code"))
#' admin_cols <- c("admin1_code", "admin2_code")
#' neighbors <- get_neighbors(fakeland, admin_cols = admin_cols)
#' ri_data <- withr::with_seed(42, {
#'   dummy_yearly_ri_data |>
#'     impute_missing_doses() |>
#'     shift_doses(
#'       vs_info = prep_dummy_vs_info,
#'       birth_seasonality = dummy_birth_seasonality
#'     )
#' })
#'
#' # Admin unit-years with more OPV0 doses than live births
#' sum(ri_data$OPV0 > ri_data$live_births)
#'
#' # Redistribute extra doses to neighbours up to two levels away
#' # (admin units are processed in random order, hence the seed)
#' redistributed <- withr::with_seed(42, {
#'   handle_extra_doses(ri_data, neighbors = neighbors, max_level = 2)
#' })
#' sum(redistributed$OPV0 > redistributed$live_births)
#'
#' # Discard extra doses ...
#' discarded <- handle_extra_doses(ri_data, hed_assumption = "discard")
#' sum(discarded$OPV0 > discarded$live_births)
#' # ... or scale live births up to the largest dose count
#' scaled <- handle_extra_doses(ri_data, hed_assumption = "scale")
#' sum(scaled$live_births) - sum(ri_data$live_births)
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
#' }
#'
#' @seealso [shift_doses()], [compute_immunity()], [compute_immunity_samples()], [get_neighbors()], [validate_ri_data()],
#' [config_pviem()]
#'
#' @export
#'
handle_extra_doses <- function(
  ri_data,
  ...,
  neighbors = NULL,
  max_level = 1,
  hed_assumption = "redistribute",
  in_place = FALSE,
  quiet = TRUE
) {
  abort_unused_args()

  hed_assumption <- match.arg(hed_assumption, choices = pviem_env$HED_ASSUMPTIONS)

  if (hed_assumption == "redistribute") {
    abort_bad_arg_type(
      arg = neighbors,
      classes = 'list',
      must_msg = 'be a named list of neighborhood by level per administrative unit gotten using get_neighbors()'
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


#' @title Redistribute extra doses to neighboring administrative units for a given time point
#' @description Redistributes extra doses for a given time point based on neighboring administrative unit
#' availability.
#'
#' @inheritParams commonParamsHED
#'
#' @param admin_units `[character]` A character vector of administrative unit identifiers corresponding
#' to the order of the `focus_dose` and `birth_cohort` vectors.
#'
#' @param focus_time `[numeric | list<numeric(1)>]` A numeric vector/list of length 1 for yearly data or 2
#' for monthly data representing the time point (year or year-month) for which to redistribute extra doses.
#'
#' @param focus_dose `[dose = numeric]` A named numeric sequence representing the number of children
#' who received the focus dose (which is the name) in each administrative unit for the focus time.
#'
#' @param birth_cohort `[numeric]` A vector representing the number of babies born at a
#' specific time point (birth cohort) and administrative unit.
#'
#' @return `[numeric]` A vector of redistributed dose values for the focus time across all administrative units.
#'
#' @details See [handle_extra_doses()] for full details about redistribution behaviour.
#'
#' @keywords internal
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
  # is the maximum length of neighbors across administrative units. This is to avoid unnecessary
  # iterations when the specified max_level cannot be reached for any administrative unit.
  while (level <= max_level) {
    for (focus_donor in donors) {
      focus_admin_unit <- admin_units[focus_donor]
      neighbors_ <- neighbors[[focus_admin_unit]]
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
            "%g %s doses have been lost during redistribution as neighboring administrative units up to %g level are full for %s birth cohort.",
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
