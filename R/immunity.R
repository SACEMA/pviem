#' Estimate immunity
#'
#' Compute immunity based on redistributed doses and vaccine efficacy.
#'
#' @inheritParams commonParams
#'
#' @return A data frame containing computed immunity estimates by district, year, serotype and vaccine.
#' The columns are: `dist_code`, `year`, `serotype`, `vaccine`, `immunity_level`, `zero_dose` and `live_births`.
#' `immunity_level` is the proportion of individuals who get immunity from a given vaccine while `zero_dose` is the
#' proportion of individuals who did not receive any dose of a given  vaccine in a birth cohort.
#'
#' @note
#' Ideally, 'doses_data' should be the output of [handle_extra_doses()] to make sure that no dose count exceed the
#' birth cohort.
#'
#' @export
#'
compute_immunity <- function(doses_data, efficacy, dd_assumption = "organised") {
  vax_patt <- efficacy$vaccine |> unique() |> paste(collapse = "|")

  is_between <- function(x, from, to) {
    is_na_from <- is.na(from)
    is_na_to <- is.na(to)
    dplyr::between(x, from, to) |
      (is_na_from & (is_na_to | x <= to)) |
      (is_na_to & from <= x)
  }

  doses_data %>%
    pivot_longer(matches(vax_patt, perl = TRUE), names_to = "dose", values_to = "doses") %>%
    left_join(efficacy, by = c("dose")) %>%
    dplyr::filter(!is.na(efficacy) & is_between(year, from, to)) %>%
    group_by(dist_code, year, serotype, vaccine) %>%
    arrange(dose, .by_group = TRUE) %>%
    group_modify(
      ~ {
        .x %>%
          mutate(
            distributed_doses = distribute_doses(doses, live_births[1], dd_assumption) / live_births,
            .after = "doses"
          )
      }
    ) %>%
    dplyr::summarise(
      immunity_level = sum(distributed_doses * efficacy),
      zero_dose = 1 - sum(distributed_doses),
      live_births = dplyr::first(live_births),
      .groups = "keep"
    ) %>%
    # mutate(immunity_level = immunity_level / live_births) %>%
    ungroup()
}


#' Estimate immunity by immunity type.
#'
#' Compute immunity by age group based on computed immunity and population sizes by age group.
#'
#' @inheritParams commonParams
#' @param immunity_estimates A data frame containing computed immunity estimates by vaccine.
#'
#' @return A data frame containing computed immunity estimates by district, year, serotype and immunity type.
#' The columns are: `dist_code`, `year`, `serotype`, `type`, `immunity_level` and `live_births`. `type` is the immunity type
#' and `immunity_level` is the proportion of individuals who get immunity of a given type in a birth cohort.
#'
#' @export
#'
compute_immunity_by_type <- function(immunity_estimates, vax_imm_type = NULL, rho = .5) {
  vax_imm_type <- vax_imm_type %||% list(OPV = c("mucosal", "humoral"), IPV = "humoral")

  immunity_estimates %>%
    mutate(type = vax_imm_type[vaccine]) %>%
    tidyr::unnest(type) %>%
    group_by(dist_code, year, serotype, type) %>%
    arrange(vaccine, .by_group = TRUE) %>%
    group_modify(
      ~ {
        if (nrow(.x) > 1) {
          dplyr::tibble(
            immunity_level = calculate_multi_immunity(.x$immunity_level, rho = rho),
            live_births = .x$live_births[1]
          )
        } else {
          .x %>% select(immunity_level, live_births)
        }
      }
    ) %>%
    ungroup()
}


#' Estimate immunity by age group.
#'
#' Compute immunity by age group based on computed immunity and population sizes by age group.
#'
#' @param immunity A data frame containing computed immunity.
#' @param prov_pop_sizes_by_age A data frame containing population sizes by age group.
#'
#' @return A data frame containing computed immunity by district, vaccine and age group.
#'
#' @export
#'
compute_immunity_by_age_group <- function(immunity, prov_pop_sizes_by_age) {
  immunity %>%
    mutate(age = 2022 - as.numeric(year)) %>%
    left_join(prov_pop_sizes_by_age, by = c("dist_code", "age")) %>%
    group_by(dist_code, vaccine, age_group) %>%
    dplyr::summarise(immune = sum(immunity_level * pop_size) / sum(pop_size)) %>%
    mutate(type = dplyr::if_else(vaccine == "IPV", "humoral", "mucosal")) %>%
    ungroup()
}


#' Distribute doses
#'
#' Distribute doses by allocating the number of babies who have received exactly a given number of doses.
#'
#' @inheritParams commonParams
#' @param doses A vector of doses to be distributed. The nth element represents the number of babies who
#'  received the nth dose.
#' @param pop_size A numeric value representing the population size. This value is typically the live births
#'  (number of babies born in a given year). This is only used if `dd_assumption` is "random".
#'
#' @return A vector of distributed doses. The nth element represents the number of babies who have received
#' exactly n doses.
#'
#' @examples
#' doses <- c(4000, 9000, 5000, 7000)
#' pop_size <- 10000
#' distribute_doses(doses, pop_size, dd_assumption = "organised") #> [1] 2000 2000 1000 4000
#' #' distribute_doses(doses, pop_size, dd_assumption = "random")
#'
#' @export
#'
distribute_doses <- function(doses, pop_size = NULL, dd_assumption = "organised") {
  dd_assumption <- match.arg(dd_assumption, choices = dd_assumption_options)
  n_doses <- length(doses)

  if (dd_assumption == "organised") {
    doses <- doses[order(doses, decreasing = T)]
    doses[1:(n_doses - 1)] <- doses[1:(n_doses - 1)] - doses[2:n_doses]
    doses
  } else {
    stopifnot(!is.null(pop_size))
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
