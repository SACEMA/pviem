#' @title Preprocess vaccine efficacy data
#' @description Transforms the vaccine efficacy data to ensure that all vaccine efficacy
#' values are n-doses efficacy.
#'
#' @param efficacy `[data.frame]` Vaccine doses efficacy estimates table which is structured
#' as [efficacy_default].
#'
#' @inheritParams paramVSAny
#'
#' @return `[data.frame]` Vaccine doses efficacy estimates table preprocessed which is structured
#' as [prep_dummy_efficacy].
#'
#' @examples
#' vs_info <- preprocess_vs_info(dummy_vs_info)
#'
#' # Raw estimates mix per-dose and n-doses efficacy, and combined serotypes
#' # (e.g. 'PV12')
#' head(efficacy_default)
#'
#' # Preprocessed: one row per serotype and dose, all expressed as n-doses efficacy
#' efficacy <- preprocess_efficacy(efficacy_default, vs_info)
#' head(efficacy)
#'
#' @seealso [preprocess_vs_info()], [efficacy_default], [prep_dummy_efficacy],
#' [compute_immunity_samples()]
#'
#' @export
#'
preprocess_efficacy <- function(efficacy, vs_info) {
  validate_efficacy(efficacy, vs_info, preprocessed = FALSE)

  # vax_patt <- vs_info$vaccine |> unique() |> paste(collapse = "|")
  vax_patt <- make_pattern(vs_info$vaccine)
  #! Convert vs_info to data.table if not already
  vs_info <- to_dt(vs_info)
  efficacy <- to_dt(efficacy, copy = TRUE)

  efficacy[,
    vaccine := stringi::stri_extract_first_regex(vaccine_type, vax_patt)
  ][
    vs_info[, .(n_doses = .N), by = 'vaccine'],
    on = "vaccine",
    nomatch = 0L
  ][
    order(dose_num),
    {
      n <- data.table::fifelse(.N == 1, n_doses[1], 1)
      temp_dt <- .SD[rep(seq_len(.N), n)]
      temp_dt[,
        efficacy := data.table::fifelse(
          grepl(pviem_env$EFFICACY_TYPE_PATT$per_dose, type, perl = TRUE, ignore.case = TRUE),
          compute_ndoses_efficacy(efficacy),
          efficacy
        )
      ]
      temp_dt[, dose := paste0(vaccine, data.table::frank(efficacy) + min(dose_num) - 1)]
      prefix <- stringi::stri_extract_first_regex(.BY[[1]], "[A-Za-z]+")
      digits <- stringi::stri_extract_last_regex(.BY[[1]], "\\d+") |> strsplit("", perl = TRUE) |> unlist()
      sero <- paste0(prefix, digits)
      n = length(digits)
      temp_dt[rep(seq_len(.N), n)][, sero := rep(paste0(prefix, digits), each = .N / n)]
    },
    by = .(serotype, vaccine, vaccine_type)
  ][,
    .(serotype = sero, vaccine, vaccine_type, dose, efficacy, from, to)
  ] #[order(vaccine, vaccine_type, serotype, dose)]
}


# $$ndoses\_efficacy_k = 1 - \prod_{i=1}^{k} (1 - perdose\_efficacy_i)$$
# where $k \in {0,1,\dots, n}$ with $n$ being the number of doses.

#' @title Convert per-dose efficacy to n-doses efficacy
#' @description Calculates the n-doses efficacy from per-dose efficacy values
#'
#' @param efficacy `[numeric]` A vector of per-dose efficacy values for a given vaccine. It is
#' expected to be either a single value or a vector of length equal to `n_doses`. A
#' single value assumes that the same efficacy applies to all doses. In this case, `n_doses`
#' should be specified.
#' @param n_doses `[numeric(1)]` The number of doses to consider. If NULL, it will be set
#' to the length of efficacy.
#'
#' @return A vector of n-doses efficacy values.
#'
#' @examples
#'  pviem:::compute_ndoses_efficacy(c(0.4, 0.5)) #> [1] 0.4 0.7
#'  pviem:::compute_ndoses_efficacy(0.5, n_doses = 3) #> [1] 0.5 0.75 0.875
#'
#' @keywords internal
#'
compute_ndoses_efficacy = function(efficacy, ..., n_doses = NULL) {
  abort_unused_args()

  n_eff <- length(efficacy)
  n_doses <- if (is.null(n_doses)) n_eff else n_doses
  if (n_eff > 1 & n_eff != n_doses) {
    abort_bad_arg(
      arg = sprintf("n_doses=%d", n_doses),
      must = sprintf("be equal to #efficacy=%d when #efficacy > 1", n_eff)
    )
  }
  efficacy = if (n_eff == 1) rep(efficacy, n_doses) else efficacy
  1 - cumprod(1 - efficacy)
}
