#' @title Estimate vaccine-derived immunity
#' @description
#' * `compute_immunity()`: Estimate immunity based on handled extra-doses routine immunization data and
#' dose-specific vaccine efficacy.
#' * `compute_immunity_by_type()`: Estimate immunity by immunity type based on computed immunity by
#' `compute_immunity()` and immunity type conferred by each vaccine.
#'
#' @inheritParams commonParamsImpute
#' @inheritParams commonParams
#'
#' @param dd_assumption `['organised' | 'random']` Indicates assumptions about dose receipt patterns
#' when computing immunity (see **Dose receipt patterns assumptions** section in details).
#'
#' @return
#' * `compute_immunity()`: `[data.table]` Immunity estimates by administrative unit, year, month (if
#' applicable), serotype and vaccine. The columns are: administrative unit, year and month (if applicable)
#' columns, defined in the `admin`, `year`, `month` (if `monthly = TRUE`) arguments of [config_pviem()]
#' respectively, with `serotype`, `vaccine`, `immunity_level`, `zero_dose` and `live_births` columns.
#' `immunity_level` is the immunity estimate calculated as the proportion of individuals who acquire
#' immunity from a given vaccine while `zero_dose` is the proportion of individuals who did not receive
#' any dose of a given  vaccine in a birth cohort.
#' * `compute_immunity_by_type()`: `[data.table]` Immunity estimates by administrative unit, year, month
#' (if applicable), serotype and immunity type. The columns are the same as for the previous function
#' with `vaccine` column replaced by `type` column holding the immunity type. Here `immunity_level`
#' is the proportion of individuals who get immunity of a given type.
#'
#' @details
#'
#' ## Dose receipt patterns assumptions
#'
#' The assumptions about dose receipt patterns when computing immunity are crucial for accurately estimating immunity
#' levels in a population. The `dd_assumption` parameter allows you to specify these assumptions, which can
#' significantly impact the resulting immunity estimates. Here are the details of the two assumptions:
#'
#'   * `'organised'` (default): Ideally, the number of children receiving the *n*th dose of a vaccine in a given
#'   administrative unit-time should not exceed those who received the *(n-1)*th dose (or the birth cohort size for
#'   the first dose). However, real-world data often violates this logical constraint due to migration, mortality,
#'   or reporting discrepancies. The `'organised'` assumption enforces sequential consistency in dose receipt.
#'   The algorithm works as follows:
#'
#'     1. For each administrative unit-time, identify the dose with the smallest count across the vaccine series
#'     (doses 1 through *n*)
#'     2. This minimum count represents the number of children who received **all** *n* doses
#'     3. Remove this dose count from the list and subtract the *n*-dose count from each remaining count
#'     4. The minimum count from the new list represents the number of children who received *n-1* doses
#'     5. Repeat this process iteratively for *n-2*, *n-3*, down to 0 dose.
#'
#'   This process ensures no child is counted as receiving dose *k* without having received all preceding doses.
#'   The dose-specific populations are then combined with dose-specific efficacy estimates to calculate immunity
#'   levels.
#'
#'   * `'random'`: Represents a bounding case with extreme assumptions: dose numbers are recorded based solely on
#'   the child's age, independent of vaccination history. Under this scenario, receiving doses at older ages is
#'   uncorrelated with receiving doses at younger ages.
#'
#' @note
#' Ideally, `ri_data` should be the output of [handle_extra_doses()] to make sure that no dose count exceed the
#' birth cohort.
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
#'     ) |>
#'     handle_extra_doses(neighbors = neighbors)
#' })
#'
#' # Immunity by vaccine and serotype
#' immunity <- compute_immunity(ri_data, prep_dummy_efficacy)
#' head(immunity)
#'
#' # Assume doses are received independently of earlier ones (doses are sampled)
#' immunity_random <- withr::with_seed(42, {
#'   compute_immunity(ri_data, prep_dummy_efficacy, dd_assumption = "random")
#' })
#' head(immunity_random)
#'
#' # Immunity by type: OPV confers mucosal and humoral immunity, IPV only humoral
#' vax_imm_type <- list(OPV = c("mucosal", "humoral"), IPV = "humoral")
#' head(compute_immunity_by_type(immunity, vax_imm_type))
#'
#' # Assume OPV and IPV uptake are perfectly correlated
#' head(compute_immunity_by_type(immunity, vax_imm_type, rho = 1))
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
#' }
#'
#' @seealso [handle_extra_doses()], [compute_immunity_samples()], [preprocess_efficacy()], [validate_ri_data()],
#' [validate_vax_imm_type()], [config_pviem()]
#'
#' @export
#'
compute_immunity <- function(ri_data, efficacy, ..., dd_assumption = "organised") {
  abort_unused_args()

  dose_cols <- names(ri_data) %//% pviem_env$col_map$non_dose_cols
  ri_data <- to_dt(ri_data)
  efficacy <- to_dt(efficacy)

  out <- melt(ri_data, id.vars = pviem_env$col_map$non_dose_cols, variable.name = "dose", value.name = "doses")[
    efficacy,
    on = "dose",
    allow.cartesian = TRUE,
    nomatch = 0L
  ][!is.na(efficacy) & data.table::between(get(pviem_env$col_map$year), from, to), ][
    order(dose),
    {
      distributed_doses =
        distribute_doses(doses, .BY[[length(.BY)]], dd_assumption) / .BY[[length(.BY)]] # .BY[[length(.BY)]] = birth cohort
      .(
        immunity_level = sum(distributed_doses * efficacy),
        zero_dose = 1 - sum(distributed_doses)
      )
    },
    by = c(pviem_env$col_map$id_cols, "serotype", "vaccine", pviem_env$col_map$birth)
  ]
  data.table::setcolorder(out, pviem_env$col_map$birth, after = ncol(out))
  out
}


#' @rdname compute_immunity
#'
#' @param immunity_estimates `[data.table]` The immunity estimates per vaccine.
#'
#' @param vax_imm_type `[list<character>]` Named list mapping each vaccine to one or more
#' immunity types (see **Vaccine immunity type mapping** in Details). For example,
#' `list(OPV = c("mucosal", "humoral"), IPV = "humoral")`.
#'
#' @param rho `[numeric(1) | matrix]` Controls the correlation between different vaccines when calculating
#' immunity at the population level (see **Correlation between vaccines** section in details).
#'
#' @details
#'
#' ## Vaccine immunity type mapping
#'
#' The `vax_imm_type` argument allows you to specify which immunity types each vaccine confers. This should
#' be a named list where:
#'  * **Keys**: Vaccine names (e.g., "OPV", "IPV")
#'  * **Values**: Character vectors of immunity types (e.g., `c("mucosal", "humoral")`)
#'
#' If you are working exclusively with Polio's OPV and/or IPV vaccines named exactly as such in the vaccination
#' schedules table (see [dummy_vs_info]), you can omit this argument. The function defaults to:
#' `list(OPV = c("mucosal", "humoral"), IPV = "humoral")` which covers the standard Polio vaccination scenario.
#'
#' The function accommodates any number of immunity types and vaccine combinations, provided that (1) the immunity
#' types are specified in `vax_imm_type`, and (2) the corresponding vaccine doses appear in both your routine
#' immunization and efficacy estimates data.
#'
#' ## Correlation between vaccines
#'
#' The `rho` parameter controlling the correlation between different vaccines is crucial when multiple vaccines
#' contribute to the same immunity type:
#'   * `rho = 0`: Assumes that receiving one vaccine is unrelated to receiving another vaccine.
#'   * `rho = 1`: Assumes that children who receive one vaccine are as likely as possible
#'   to also receive the other vaccine.
#'   * `0 < rho < 1`: Assumes partial correlation, indicating some level of association between vaccine uptake.
#'
#' If more than two vaccines contribute to the same immunity type, `rho` can be:
#'   * a single value applied uniformly across all vaccine pairs, or
#'   * a correlation matrix specifying pairwise correlations between each vaccine. The matrix rows and columns
#'   should be named according to the vaccine names in `vax_imm_type`.
#'
#' This parameter represents assumptions about the overlap in uptake of vaccines that confer
#' the same immunity type. The calculation applies this assumption when combining vaccine-specific
#' immunity estimates.
#'
#' @export
#'
compute_immunity_by_type <- function(immunity_estimates, vax_imm_type = NULL, rho = 0) {
  # TODO: Should be part of compute_immunity()
  vax_imm_type <- vax_imm_type %||% list(OPV = c("mucosal", "humoral"), IPV = "humoral")

  type_map <- immunity_estimates[, .(type = unlist(vax_imm_type[vaccine])), by = vaccine]
  immun <- immunity_estimates[type_map, on = "vaccine", allow.cartesian = TRUE][,
    .(immunity_level = calculate_multi_immunity(immunity_level, rho_matrix = rho)),
    by = c(pviem_env$col_map$non_dose_cols, "serotype", "type")
  ]
  data.table::setcolorder(immun, pviem_env$col_map$birth, after = ncol(immun))
  immun

  # immunity_estimates[type_map, on = "vaccine", allow.cartesian = TRUE][,
  #   c(
  #     list(immunity_level = calculate_multi_immunity(immunity_level, rho_matrix = rho)),
  #     .SD[1]
  #   ),
  #   .SDcols = pviem_env$col_map$birth,
  #   by = c(pviem_env$col_map$id_cols, "serotype", "type")
  # ]
}


# #' Estimate immunity by age group.
# #'
# #' Compute immunity by age group based on computed immunity and population sizes by age group.
# #'
# #' @inheritParams compute_immunity_by_type
# #' @param prov_pop_sizes_by_age A data frame containing population sizes by age group.
# #'
# #' @return A data frame containing computed immunity by administrative unit, vaccine and age group.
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

#' @title Distribute doses
#'
#' @description Distribute doses by allocating the number of babies who have received exactly a given number of doses.
#'
#' @inheritParams commonParamsComputeImmunity
#'
#' @param doses `[numeric]` A vector of doses to be distributed. The nth element represents the number of babies who
#'  received the nth dose.
#'
#' @param pop_size `[numeric(1)]` A numeric value representing the population size. This value is typically the
#' live births (number of babies born in a given year or month). This is only used if `dd_assumption` is "random".
#'
#' @return `[numeric]` A vector of distributed doses. The nth element represents the number of babies who have
#' received exactly n doses.
#'
#' @keywords internal
#'
distribute_doses <- function(doses, pop_size = NULL, dd_assumption = "organised") {
  dd_assumption <- match.arg(dd_assumption, choices = pviem_env$DD_ASSUMPTIONS)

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
