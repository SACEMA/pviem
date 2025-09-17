#' Estimate immunity
#'
#' Compute immunity based on redistributed doses and vaccine efficacy.
#'
#' @inheritParams commonParams
#' @param redistributed_doses A data frame containing redistributed doses as the return value of [handle_extra_doses()].
#'
#' @return A data frame containing the computed immunity per district, year and vaccine. The columns are: `dist_code`, `year`,
#' `vaccine`, `immune`, `live_births` and `immune_prop`. `immune` is the number of immune individuals and `immune_prop` is the
#' proportion of immune individuals in the number of babies born in a given district in a given year (`live_births`).
#'
#' @export
#'
compute_immunity <- function(redistributed_doses, efficacy, dd_assumption = "organised") {
  vax_patt <- efficacy$vaccine |> unique() |> paste(collapse = "|")

  is_between <- function(x, from, to) {
    is_na_from <- is.na(from)
    is_na_to <- is.na(to)
    dplyr::between(x, from, to) |
      (is_na_from & (is_na_to | x <= to)) |
      (is_na_to & from <= x)
  }

  redistributed_doses %>%
    pivot_longer(matches(vax_patt, perl = TRUE), names_to = "dose", values_to = "doses") %>%
    left_join(efficacy, by = c("dose")) %>%
    # dplyr::filter(!is.na(efficacy) & dplyr::between(year, from, to)) %>%
    dplyr::filter(!is.na(efficacy) & is_between(year, from, to)) %>%
    group_by(dist_code, year, serotype, vaccine) %>%
    arrange(dose, .by_group = TRUE) %>%
    group_modify(~ {
      .x %>%
        mutate(distributed_doses = distribute_doses(doses, live_births[1], dd_assumption), .after="doses")
    }) %>%
    dplyr::summarise(immune = round(sum(distributed_doses * efficacy)),
                     live_births = dplyr::first(live_births),
                     # coverage = sum(distributed_doses) / live_births,
                     .groups = "keep") %>%
    mutate(immune_prop = immune / live_births, .after = "immune") %>%
    ungroup()
}


#' Estimate immunity by immunity type.
#'
#' Compute immunity by age group based on computed immunity and population sizes by age group.
#'
#' @param immunity A data frame containing computed immunity by vaccine.
#' @param vax_imm_type A list mapping vaccines to immunity types. The names of the list are the vaccine names
#' (e.g., "OPV", "IPV") and the values are the immunity types (e.g., "mucosal", "humoral"). A vaccine can map to
#' multiple immunity types given as a vector of strings (e.g., `list(OPV = c("mucosal", "humoral"), IPV = "humoral")`).
#' @param rho A numeric value between 0 and 1 representing the correlation coefficient for computing multi-immunity.
#'
#' @return A data frame containing computed immunity by district, vaccine and immunity type.
#'
#' @export
#'
compute_immunity_by_type <- function(immunity, vax_imm_type, rho = .5) {
  immunity %>%
    mutate(type = vax_imm_type[vaccine]) %>%
    tidyr::unnest(type) %>%
    group_by(dist_code, year, serotype, type) %>%
    arrange(vaccine, .by_group = TRUE) %>%
    group_modify(~ {
      if (nrow(.x) > 1) {
          dplyr::tibble(
            immune_prop = calculate_multi_immunity(.x$immune_prop, rho = rho),
            live_births = dplyr::first(.x$live_births)
          )
      } else .x %>% select(immune_prop, live_births)
    }) %>%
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
    dplyr::summarise(immune = sum(immune_prop * pop_size) / sum(pop_size)) %>%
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
distribute_doses = function(doses, pop_size = NULL, dd_assumption = "organised") {
  dd_assumption = match.arg(dd_assumption, choices = dd_assumption_options)
  n_doses <- length(doses)

  if (dd_assumption == "organised") {
    doses <- doses[order(doses, decreasing = T)]
    doses[1:(n_doses-1)] <- doses[1:(n_doses-1)] - doses[2:n_doses]
    doses
  } else {
    stopifnot(!is.null(pop_size))
    a <- doses / pop_size
    p <- prod(1-a) |>
      c(seq_along(doses) |>
          sapply(\(k) utils::combn(n_doses, k, simplify = FALSE) |>
                   sapply(\(indices) prod(a[indices]) * prod(1 - a[-indices])) |> sum()))
    stats::rmultinom(n=1, size=pop_size, prob=p)[2:(n_doses+1),1]
  }
}
