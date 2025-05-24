#' Sample missing values from a ratio
#'
#' Fill missing values in a vector `x` based on the ratio `r` and the denominator `den`.
#'
#' @param r A vector of ratios. It might contains `NA` as it is supposed to be computed as ` r = x / den`. However, it
#'  should contains at least one non-null value.
#' @param x A vector with missing values to be filled (dose count).
#' @param den A vector of denominators such that `x = r * den`. It is supposed to be the denominator used to compute the ` r`.
#' @param mode A character string indicating the sampling mode. Either:
#'  * "uniform" (default): Sample uniformly from all non-null ratios for each missing value.
#'  * "normal": Sample normally from the ratios. The closest non-null ratios to a missing value will have the highest
#'  probability of being sampled.
#'
#' @return A vector `x` with missing values filled.
#'
#' @examples
#' x <- c(10, 12, NA, 16, NA, 20)
#' den <- c(15, NA, 30, 32, 40)
#' r <- x / den
#' sample(r, x, den)
#'
#' @note
#' `r`, `x`, and `den` should be of the same length.
#'
#' Normal sampling is not implemented yet.
#'
#'@noRd
#'
sampler <- function(r, x, den, mode = c("uniform", "normal")) {
  mode <- match.arg(mode)
  na_idx <- which(is.na(x))
  if (length(na_idx)) {
    notnull <- which(!is.na(r) & x != 0 & den != 0)
    # stopifnot(length(notnull))
    if (!length(notnull)) stop("No valid ratio to sample from")

    if (mode == "uniform") {
      x[na_idx] <- sample(r[notnull], length(na_idx), replace = TRUE) * den[na_idx]
    } else { # TODO: normal sampling to be implemented
      stop("Normal sampling not implemented yet")
    }
  }
  x |> round()
}


#' Compute bootstrap samples
#'
#' Calculate the ratios to be used for bootstrapping using the pair of doses in the `sample_pair` argument.
#'
#' @inheritParams commonParams
#'
#' @return A data frame containing the ratios for bootstrapping. The columns are the same as in `known_doses` with the addition
#'  of `live_births` column.
#'
#' @note
#'  By dose, we mean the identifier of each given dose for each vaccine which is the vaccine name and the dose number concatenated
#'  as described in the `known_doses` argument.
#'
#' @export
#'
compute_boot_sample <- function(known_doses, live_births, sample_pair) {
  known_doses %>%
    left_join(live_births, by = c("dist_code", "year")) %>%
    group_by(dist_code) %>%
    group_modify(~ {
      .x %>%
        mutate(across(all_of(names(sample_pair)), ~ .x / get(sample_pair[[cur_column()]])))
    }) %>%
    ungroup()
}


#' Bootstrap doses
#'
#' Compute bootstrapped doses based on the ratios in `doses_ratio` and the doses count in `known_doses` with respect to the pair of doses
#' in `sample_pair`.
#'
#' @inheritParams commonParams
#' @inherit compute_boot_sample
#'
#' @return A data frame containing the bootstrapped doses. The columns are the same as in `doses_ratio`.
#'
#' @seealso [compute_boot_sample()]
#'
#' @export
#'
boot_doses <- function(known_doses, doses_ratio, sample_pair, sample_mode = "uniform") {
  known_doses %>%
    left_join(doses_ratio, by = c("dist_code", "year"), suffix = c("", "_ratio")) %>%
    group_by(dist_code) %>%
    arrange(year, .by_group = TRUE) %>%
    group_modify(~ {
      for (dose in names(sample_pair)) {
        .x[[dose]] <- sampler(.x[[str_c(dose, "_ratio")]], .x[[dose]], .x[[sample_pair[[dose]]]], sample_mode)
      }
      .x
    }) %>%
    ungroup() %>%
    select(-matches("_ratio"))
}
