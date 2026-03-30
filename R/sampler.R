#' Sample missing values from a ratio
#'
#' Fill missing values in a vector `x` based on the ratio `r` and the denominator `den`.
#'
#' @inheritParams commonParams
#' @param target `[numeric]` A vector with missing values to be filled (dose count).
#' However, it should contains at least one non-null value.
#' @param reference `[numeric]` A vector with the same length as `target` used as the denominator.
#'
#' @return `[numeric]` `target` with missing values filled.
#'
#' @examples
#' target <- c(10, 12, NA, 24, NA, 20)
#' reference <- c(15, NA, 30, 16, 40, 25)
#' pviem:::sampler(target, reference, "stochastic", "uniform")
#'
#' @keywords internal
#'
sampler <- function(
  target,
  reference,
  imputation_mode,
  sample_mode,
  bandwidth = 1.0,
  zero.rm = TRUE,
  .sampler_args = rlang::list2()
) {
  na_idx <- which(is.na(target))
  if (length(na_idx)) {
    ratio <- target / reference
    abort_on_condition_fail(
      condition = !anyNA(reference[na_idx]),
      msg = "Cannot impute missing values when both the numerator and denominator are missing."
    ) # TODO: Handle this case (#11)
    notnull_idx <- which(is.finite(ratio) & (!zero.rm | target != 0))
    abort_on_condition_fail(
      condition = length(notnull_idx) > 0,
      msg = paste(
        "No valid ratio to sample from. Check if you have at least one non-NA value",
        "in each district across the years for both the numerator and denominator."
      )
    )

    # Standard stochastic imputation modes
    if (imputation_mode == "stochastic") {
      r_sampled <- switch(
        sample_mode,
        uniform = sample(ratio[notnull_idx], length(na_idx), replace = TRUE),
        position = positional_sampler(ratio, na_idx, notnull_idx, bandwidth, method = "position"),
        gaussian = positional_sampler(ratio, na_idx, notnull_idx, bandwidth, method = "gaussian"),
        abort_bad_arg(
          arg = "For 'imputation_mode = stochastic', sample_mode",
          must = sprintf("be one of '%s'", paste(pviem_env$SAMPLE_MODES['stochastic'], collapse = "', '"))
        )
      )
    } else if (imputation_mode == "deterministic") {
      # Standard deterministic imputation modes
      r_sampled <- switch(
        sample_mode,
        mean = mean(ratio[notnull_idx]),
        min = min(ratio[notnull_idx]),
        max = max(ratio[notnull_idx]),
        median = stats::median(ratio[notnull_idx]),
        abort_bad_arg(
          arg = "For imputation_mode = 'deterministic', sample_mode",
          must = sprintf("be one of '%s'", paste(pviem_env$SAMPLE_MODES['deterministic'], collapse = "', '"))
        )
      )
    } else if (imputation_mode == "custom") {
      # Handle custom imputation mode
      # r_sampled <- custom_sampler(r, na_idx, notnull_idx, fun = sample_mode, ...)
      r_sampled <- rlang::inject(sample_mode(
        ratio,
        na_idx,
        notnull_idx,
        !!!.sampler_args
      ))
    } else {
      # Handle unknown mode
      abort_bad_arg(
        arg = "imputation_mode",
        must = sprintf("be one of '%s'", paste(pviem_env$IMPUTATION_MODES, collapse = "', '"))
      )
    }
    target[na_idx] <- reference[na_idx] * r_sampled
  }
  round(target)
}

# #' Sample missing values from a ratio
# #'
# #' Fill missing values in a vector `x` based on the ratio `r` and the denominator `den`.
# #'
# #' @inheritParams commonParams
# #' @param r `[numeric]` A vector of ratios. It might contains `NA` as it is supposed to be computed as ` r = x / den`.
# #' However, it should contains at least one non-null value.
# #' @param x `[numeric]` A vector with missing values to be filled (dose count).
# #' @param den `[numeric]` A vector of denominators such that `x = r * den`. It is supposed to be the denominator used
# #' to compute the` r`.
# #'
# #' @return A vector `x` with missing values filled.
# #'
# #' @examples
# #' \dontrun{
# #'   x <- c(10, 12, NA, 24, NA, 20)
# #'   den <- c(15, NA, 30, 16, 40, 25)
# #'   r <- x / den
# #'   sampler(r, x, den)
# #' }
# #'
# #' @note
# #' `r`, `x`, and `den` should be of the same length.
# #'
# #' Normal sampling is not implemented yet.
# #'
# #' @keywords internal
# #'
# sampler2 <- function(
#   r,
#   x,
#   den,
#   imputation_mode,
#   sample_mode,
#   bandwidth = 1.0,
#   zero.rm = TRUE,
#   .sampler_args = rlang::list2()
# ) {
#   na_idx <- which(is.na(x))
#   if (length(na_idx)) {
#     abort_on_condition_fail(
#       condition = !anyNA(den[na_idx]),
#       msg = "Cannot impute missing values when both the numerator and denominator are missing."
#     ) # TODO: Handle this case (#11)
#     notnull_idx <- which(is.finite(r) & (!zero.rm | r != 0))
#     abort_on_condition_fail(
#       condition = length(notnull_idx) > 0,
#       msg = paste(
#         "No valid ratio to sample from. Check if you have at least one non-NA value",
#         "in each district across the years for both the numerator and denominator."
#       )
#     )

#     # Standard stochastic imputation modes
#     if (imputation_mode == "stochastic") {
#       r_sampled <- switch(
#         sample_mode,
#         uniform = sample(r[notnull_idx], length(na_idx), replace = TRUE),
#         position = positional_sampler(r, na_idx, notnull_idx, bandwidth, method = "position"),
#         gaussian = positional_sampler(r, na_idx, notnull_idx, bandwidth, method = "gaussian"),
#         abort_bad_arg(
#           arg = "For 'imputation_mode = stochastic', sample_mode",
#           must = sprintf("be one of '%s'", paste(pviem_env$SAMPLE_MODES['stochastic'], collapse = "', '"))
#         )
#       )
#     } else if (imputation_mode == "deterministic") {
#       # Standard deterministic imputation modes
#       r_sampled <- switch(
#         sample_mode,
#         mean = mean(r[notnull_idx]),
#         min = min(r[notnull_idx]),
#         max = max(r[notnull_idx]),
#         median = stats::median(r[notnull_idx]),
#         abort_bad_arg(
#           arg = "For imputation_mode = 'deterministic', sample_mode",
#           must = sprintf("be one of '%s'", paste(pviem_env$SAMPLE_MODES['deterministic'], collapse = "', '"))
#         )
#       )
#     } else if (imputation_mode == "custom") {
#       # Handle custom imputation mode
#       # r_sampled <- custom_sampler(r, na_idx, notnull_idx, fun = sample_mode, ...)
#       r_sampled <- rlang::inject(sample_mode(
#         r = r,
#         na_idx = na_idx,
#         notnull_idx = notnull_idx,
#         !!!.sampler_args
#       ))
#     } else {
#       # Handle unknown mode
#       abort_bad_arg(
#         arg = "imputation_mode",
#         must = sprintf("be one of '%s'", paste(pviem_env$IMPUTATION_MODES, collapse = "', '"))
#       )
#     }

#     x[na_idx] <- den[na_idx] * r_sampled
#   }
#   x |> round()
# }

#' Sample missing values from non-null values
#'
#' Fill missing values in a vector `r` based on the non-null values and their positions.
#'
#' @inheritParams sampler
#' @param na_idx `[numeric]` A vector of indices of missing values in `r`.
#' @param notnull_idx `[numeric]` A vector of indices of non-null (exclude 0) values in `r`.
#' @param method `['position'|'gaussian']` The sampling method.
#'
#' @return A vector of length equal to the number of missing values in `r` with sampled values.
#'
#' @keywords internal
#'
positional_sampler <- function(r, na_idx, notnull_idx, bandwidth = 1.0, method = c("position", "gaussian")) {
  # Precompute all Gaussian weights matrix
  distances <- outer(na_idx, notnull_idx, \(i, j) abs(i - j))
  weights = switch(
    match.arg(method),
    position = 1 / distances,
    gaussian = stats::dnorm(distances, mean = 0, sd = bandwidth)
  )
  # Normalize rows to get probabilities
  weights <- weights / rowSums(weights)

  r[na_idx] <- 1:length(na_idx) |>
    sapply(\(i) sample(r[notnull_idx], size = 1, prob = weights[i, ]))
}


#' @description
#' Fill missing values in a vector `r` based on the non-null values using a custom function.
#'
#' @inherit positional_sampler
#' @param fun `[function(1)]` A function that takes as first three arguments `r` (ratios vector), `na_idx` (missing values index vector),
#' and `notnull_idx` (non null values index vector) respectively and returns a vector of only sampled values.
#'
#' @keywords internal
#'
custom_sampler <- function(r, na_idx, notnull_idx, fun, ...) {
  # Might be replaced match.fun or validate custom sampler
  # if (!is.numeric(x)) stop("x must be numeric")
  # if (!is.function(fun)) stop("fun must be a function")

  # Apply function and return result
  r_sampled <- fun(r = r, na_idx = na_idx, notnull_idx = notnull_idx, ...)

  # Quick output validation
  if (length(r_sampled) != 1 && length(r_sampled) != length(na_idx)) {
    abort_bad_arg(
      arg = "For imputation_mode = 'custom', sample_mode function",
      must = sprintf(
        "return single value or vector of length, the number of missing values which is %d",
        length(na_idx)
      )
    )
  }

  r_sampled
}
