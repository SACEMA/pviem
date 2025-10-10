#' Estimate immunity
#'
#' @description
#' * `compute_immunity()`: Compute immunity based on handled extra-doses routine immunization data and
#' dose-specific vaccine efficacy.
#' * `compute_immunity_by_type()`: Compute immunity by immunity type based on computed immunity by
#' `compute_immunity()` and immunity type conferred by each vaccine.
#'
#' @inheritParams commonParams
#'
#' @return
#' * `compute_immunity()`: A data frame containing computed immunity estimates by district, year, serotype and vaccine.
#' The columns are: `dist_code`, `year`, `serotype`, `vaccine`, `immunity_level`, `zero_dose` and `live_births`.
#' `immunity_level` is the proportion of individuals who get immunity from a given vaccine while `zero_dose` is the
#' proportion of individuals who did not receive any dose of a given  vaccine in a birth cohort.
#' * `compute_immunity_by_type()`: A data frame containing computed immunity estimates by district, year, serotype and
#' immunity type. The columns are the same as in `compute_immunity()` with the addition of `type` column which is the
#' immunity type and `vaccine` column is removed. Here `immunity_level` is the proportion of individuals who get
#' immunity of a given type.
#'
#' @note
#' Ideally, `ri_data` should be the output of [handle_extra_doses()] to make sure that no dose count exceed the
#' birth cohort.
#'
#' @seealso [handle_extra_doses()], [compute_immunity_sample()], [validate_ri_data()], [preprocess_efficacy()]
#'
#' @export
#'
compute_immunity <- function(ri_data, efficacy, dd_assumption = "organised") {
  # vax_patt <- efficacy$vaccine |> unique() |> paste(collapse = "|")

  dose_cols <- names(ri_data) %//% .non_dose_cols
  # ri_data %>%
  #   # pivot_longer(matches(vax_patt, perl = TRUE), names_to = "dose", values_to = "doses") %>%
  #   pivot_longer(dplyr::all_of(dose_cols), names_to = "dose", values_to = "doses") %>%
  #   left_join(efficacy, by = "dose", relationship = 'many-to-many') %>%
  #   dplyr::filter(!is.na(efficacy) & is_between(year, from, to)) %>%
  #   mutate(
  #     distributed_doses = distribute_doses(doses, live_births[1], dd_assumption) / live_births,
  #     .by = c('dist_code', 'year', 'serotype', 'vaccine'),
  #     .after = "doses"
  #   ) %>%
  #   dplyr::summarise(
  #     immunity_level = sum(distributed_doses * efficacy),
  #     zero_dose = 1 - sum(distributed_doses),
  #     live_births = live_births[1],
  #     .by = c('dist_code', 'year', 'serotype', 'vaccine')
  #   )

  melt(as.data.table(ri_data), id.vars = .non_dose_cols, variable.name = "dose", value.name = "doses")[
    as.data.table(efficacy),
    on = "dose",
    allow.cartesian = TRUE,
    nomatch = 0L
  ][!is.na(efficacy) & is_between(year, from, to), ][
    order(dose),
    {
      distributed_doses = distribute_doses(doses, live_births[1], dd_assumption) / live_births
      list(
        immunity_level = sum(distributed_doses * efficacy),
        zero_dose = 1 - sum(distributed_doses),
        live_births = live_births[1]
      )
    },
    by = .(dist_code, year, serotype, vaccine)
  ]
}


#' @rdname compute_immunity
#'
#' @param immunity_estimates `[data.frame(1)]` Data frame containing computed immunity estimates by vaccine.
#'
#' @export
#'
compute_immunity_by_type <- function(immunity_estimates, vax_imm_type = NULL, rho = .5) {
  vax_imm_type <- vax_imm_type %||% list(OPV = c("mucosal", "humoral"), IPV = "humoral")

  # immunity_estimates %>%
  #   mutate(type = vax_imm_type[vaccine]) %>%
  #   tidyr::unnest(type) %>%
  #   dplyr::summarise(
  #     immunity_level = calculate_multi_immunity(immunity_level, rho_matrix = rho),
  #     live_births = live_births[1],
  #     .by = c('dist_code', 'year', 'serotype', 'type')
  #   )

  immunity_estimates[, .(type = unlist(vax_imm_type[vaccine])), by = names(immunity_estimates)][,
    .(
      immunity_level = calculate_multi_immunity(immunity_level, rho_matrix = rho),
      live_births = live_births[1]
    ),
    by = .(dist_code, year, serotype, type)
  ]
}


# #' Estimate immunity by age group.
# #'
# #' Compute immunity by age group based on computed immunity and population sizes by age group.
# #'
# #' @inheritParams compute_immunity_by_type
# #' @param prov_pop_sizes_by_age A data frame containing population sizes by age group.
# #'
# #' @return A data frame containing computed immunity by district, vaccine and age group.
# #'
# #' @export
# #'
# compute_immunity_by_age_group <- function(immunity_estimates, prov_pop_sizes_by_age) {
#   immunity_estimates %>%
#     mutate(age = 2022 - as.numeric(year)) %>%
#     left_join(prov_pop_sizes_by_age, by = c("dist_code", "age")) %>%
#     group_by(dist_code, vaccine, age_group) %>%
#     dplyr::summarise(immune = sum(immunity_level * pop_size) / sum(pop_size)) %>%
#     mutate(type = dplyr::if_else(vaccine == "IPV", "humoral", "mucosal")) %>%
#     ungroup()
# }

#' Distribute doses
#'
#' Distribute doses by allocating the number of babies who have received exactly a given number of doses.
#'
#' @inheritParams commonParams
#' @param doses `[numeric]` A vector of doses to be distributed. The nth element represents the number of babies who
#'  received the nth dose.
#' @param pop_size `[numeric(1)]` A numeric value representing the population size. This value is typically the live births
#'  (number of babies born in a given year). This is only used if `dd_assumption` is "random".
#'
#' @return A vector of distributed doses. The nth element represents the number of babies who have received
#' exactly n doses.
#'
#' @keywords internal
#'
distribute_doses <- function(doses, pop_size = NULL, dd_assumption = "organised") {
  dd_assumption <- match.arg(dd_assumption, choices = .dd_assumption_options)

  # Should I clip doses? For now NO as this is an internal function and I always give the right input
  n_doses <- length(doses)
  if (n_doses < 2) {
    return(doses)
  }
  if (dd_assumption == "organised") {
    doses <- doses[order(doses, decreasing = T)]
    doses[1:(n_doses - 1)] <- doses[1:(n_doses - 1)] - doses[2:n_doses]
    doses
  } else {
    if (is.null(pop_size)) {
      abort_bad_arg(
        arg = 'pop_size',
        must = "be provided for 'random' extra_doses handling assumption"
      )
    }
    a <- doses / pop_size
    p <- prod(1 - a) |>
      c(
        seq_along(doses) |>
          sapply(\(k) {
            utils::combn(n_doses, k, simplify = FALSE) |>
              sapply(\(indices) prod(a[indices]) * prod(1 - a[-indices])) |>
              sum()
          })
      )
    stats::rmultinom(n = 1, size = pop_size, prob = p)[2:(n_doses + 1), 1]
  }
}
