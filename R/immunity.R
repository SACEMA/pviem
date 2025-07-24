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
compute_immunity <- function(redistributed_doses, efficacy, dd_assumption) {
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


#' Compute immunity by age group.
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
