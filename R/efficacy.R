#' Convert per-dose efficacy to n-doses efficacy
#'
#' Calculates the n-doses efficacy from per-dose efficacy values as follows:
#' $$ndoses\_efficacy_k = 1 - \prod_{i=1}^{k} (1 - perdose\_efficacy_i)$$
#' where $k \in {0,1,\dots, n}$ with $n$ being the number of doses.
#'
#' @param efficacy A vector of per-dose efficacy values for a given vaccine. is expected to be either either a single value
#' or a vector of length equal to `n_doses`. A single value assumes that the same efficacy applies to all doses. In this case,
#' `n_doses` should be specified.
#' @param n_doses The number of doses to consider. If NULL, it will be set to the length of efficacy.
#'
#' @return A vector of n-doses efficacy values.
#'
#' @examples
#' compute_ndoses_efficacy(c(0.4, 0.5)) # `r compute_ndoses_efficacy(c(0.4, 0.5))`
#' compute_ndoses_efficacy(0.5, n_doses = 3) # `r compute_ndoses_efficacy(0.5, n_doses = 3)`
#'
#'@noRd
#'
compute_ndoses_efficacy = function(efficacy, n_doses = NULL) {
  n_eff <- length(efficacy)
  n_doses <- if(is.null(n_doses)) n_eff else n_doses
  if (n_eff > 1 & n_eff != n_doses) {
    stop(sprintf("#doses=%d should be equal to #efficacy=%d when #efficacy > 1", n_doses, n_eff))
  }
  efficacy = if (n_eff == 1) rep(efficacy, n_doses) else efficacy
  efficacy = 1 - cumprod(1-efficacy)
}


#' Preprocess vaccine efficacy data
#'
#' Transforms the vaccine efficacy data to ensure that all vaccine efficacy values are n-doses efficacy.
#'
#' @inheritParams commonParams
#' @param efficacy A data frame containing vaccine efficacy data. It should contain the columns:
#'  - `vaccine_type`: The type of vaccine which should be "IPV" or any variant of "OPV" (e.g., "tOPV", "bOPV").
#'  - `type`: The type of efficacy, either "per dose" or "n-doses".
#'  - `dose_num`: The number of each dose of a given vaccine. Should be an integer.
#'  - `efficacy`: The efficacy value for the given vaccine and dose. Should be between 0 and 1.
#'
#'  It is important to note that when the `type` is "n-doses", the `efficacy` value should be given for each dose
#'  for the corresponding vaccine. However, if the `type` is "per dose", the `efficacy` might be given for the first
#'  dose only. That case assume that the per dose efficacy is the same for all doses.
#'
#' @return A data frame of n-doses efficacy data with the following columns: `vaccine`, `vaccine_type`, `dose`, and `efficacy`.
#'
#' @export
#'
preprocess_efficacy <- function(efficacy, vs_info) {
  vax_patt <- vs_info$vaccine |> unique() |> paste(collapse = "|")
  efficacy %>%
    mutate(vaccine = stringr::str_extract(vaccine_type, vax_patt)) %>%
    left_join(vs_info %>%
                group_by(vaccine) %>%
                dplyr::tally(name = "n_doses"),
              by = "vaccine") %>%
    arrange(dose_num, from) %>%
    mutate(vaccine = forcats::fct(vaccine),
           vaccine_type = forcats::fct(vaccine_type)) %>%
    group_by(serotype, vaccine_type) %>%
    arrange(dose_num, .by_group = TRUE) %>%
    mutate(n_doses = ifelse(dplyr::n() == 1, n_doses, 1)) %>%
    tidyr::uncount(n_doses) %>%
    group_modify(~ {
      if (grepl(patterns$dose_type$per_dose, .x$type[1], perl = TRUE))
        .x %>%
          mutate(efficacy = compute_ndoses_efficacy(efficacy),
                 dose_num = rank(efficacy) + min(dose_num) - 1)
      else
        .x
    }) %>%
    ungroup() %>%
    tidyr::unite("dose", c("vaccine", "dose_num"), sep = "", remove = FALSE) %>%
    mutate(
      prefix = stringr::str_extract(serotype, "[A-Za-z]+"),
      digits = stringr::str_extract(serotype, "\\d+"),
      digits = stringr::str_split(digits, "")
    ) %>%
    tidyr::unnest(digits) %>%
    tidyr::unite("serotype", c("prefix", "digits"), sep = "") %>%
    arrange(dose_num, vaccine_type, serotype) %>%
    select(serotype, vaccine, vaccine_type, dose, efficacy, from, to)
}
