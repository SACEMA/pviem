#' Preprocess vaccine efficacy data
#'
#' Transforms the vaccine efficacy data to ensure that all vaccine efficacy values are n-doses efficacy.
#'
#' @inheritParams commonParams
#' @param efficacy `[data.frame(1)]` A data frame containing vaccine efficacy data as defined in [efficacy_default] data frame.
#'
#' @return A data frame of n-doses efficacy data as defined in [prep_efficacy_default] data.
#'
#' @seealso [preprocess_vs_info()]
#'
#' @export
#'
preprocess_efficacy <- function(efficacy, vs_info) {
  validate_vs_info(vs_info, preprocessed = TRUE)
  validate_efficacy(efficacy, preprocessed = FALSE)

  vax_patt <- vs_info$vaccine |> unique() |> paste(collapse = "|")

  efficacy %>%
    mutate(vaccine = stringr::str_extract(vaccine_type, vax_patt)) %>%
    left_join(
      vs_info %>%
        group_by(vaccine) %>%
        dplyr::tally(name = "n_doses") %>% # get the number of doses per vaccine / act like summarise()
        ungroup(),
      by = "vaccine"
    ) %>%
    group_by(vaccine, vaccine_type, serotype) %>%
    arrange(dose_num, .by_group = TRUE) %>%
    mutate(n_doses = ifelse(dplyr::n() == 1, n_doses, 1)) %>%
    tidyr::uncount(n_doses) %>%
    group_modify(
      ~ {
        if (grepl(patterns$dose_type$per_dose, .x$type[1], perl = TRUE, ignore.case = TRUE)) {
          .x %>%
            mutate(efficacy = compute_ndoses_efficacy(efficacy), dose_num = rank(efficacy) + min(dose_num) - 1)
        } else {
          .x
        }
      }
    ) %>%
    ungroup() %>%
    tidyr::unite("dose", c("vaccine", "dose_num"), sep = "", remove = FALSE) %>%
    mutate(
      prefix = stringr::str_extract(serotype, "[A-Za-z]+"),
      digits = stringr::str_extract(serotype, "\\d+"),
      digits = stringr::str_split(digits, "")
    ) %>%
    tidyr::unnest(digits) %>%
    tidyr::unite("serotype", c("prefix", "digits"), sep = "") %>%
    select(vaccine, vaccine_type, serotype, dose, efficacy, from, to) %>%
    arrange(vaccine, vaccine_type, serotype, dose)
}


# $$ndoses\_efficacy_k = 1 - \prod_{i=1}^{k} (1 - perdose\_efficacy_i)$$
# where $k \in {0,1,\dots, n}$ with $n$ being the number of doses.

#' Convert per-dose efficacy to n-doses efficacy
#'
#' Calculates the n-doses efficacy from per-dose efficacy values
#'
#' @param efficacy `[numeric]` A vector of per-dose efficacy values for a given vaccine. is expected to be either either a single value
#' or a vector of length equal to `n_doses`. A single value assumes that the same efficacy applies to all doses. In this case,
#' `n_doses` should be specified.
#' @param n_doses `[numeric(1)]` The number of doses to consider. If NULL, it will be set to the length of efficacy.
#'
#' @return A vector of n-doses efficacy values.
#'
#' @examples
#' \dontrun{
#'   compute_ndoses_efficacy(c(0.4, 0.5)) #> [1] 0.4 0.7
#'   compute_ndoses_efficacy(0.5, n_doses = 3) #> [1] 0.5 0.75 0.875
#' }
#'
#' @keywords internal
#'
compute_ndoses_efficacy = function(efficacy, n_doses = NULL) {
  n_eff <- length(efficacy)
  n_doses <- if (is.null(n_doses)) n_eff else n_doses
  if (n_eff > 1 & n_eff != n_doses) {
    stop(abort_bad_arg(
      arg = sprintf("n_doses=%d", n_doses),
      must = sprintf("be equal to #efficacy=%d when #efficacy > 1", n_eff)
    ))
  }
  efficacy = if (n_eff == 1) rep(efficacy, n_doses) else efficacy
  efficacy = 1 - cumprod(1 - efficacy)
}
