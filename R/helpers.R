#' @title Calculate population immunity from multiple vaccines
#' @description Calculate the overall probability of being immune from any of n vaccines,
#' accounting for correlated immunity.
#'
#' @param immunity_vector `[numeric]` Numeric vector. Population immunity levels from each
#' vaccine (0-1).
#' @param rho_matrix `[matrix]` Numeric matrix. Correlation matrix for immunity between
#' vaccines.
#'   * If a single number is provided, it is used for all pairs.
#'   * If NULL, independence is assumed (rho = 0 for all pairs).
#'
#' @return A numeric value representing the proportion of individuals who get a specific
#' type of immunity
#'
#' @keywords internal
#'
calculate_multi_immunity <- function(immunity_vector, rho_matrix = 0.) {
  # Input validation
  n_vaccines <- length(immunity_vector)
  if (n_vaccines < 1) {
    abort_bad_arg(
      arg = "immunity_vector",
      must = "have at least one element"
    )
  }
  if (any(immunity_vector < 0 | immunity_vector > 1)) {
    abort_bad_arg(
      arg = "immunity_vector",
      must = "have values between 0 and 1"
    )
  }
  if (n_vaccines == 1) {
    return(immunity_vector)
  }
  # Validate the correlation matrix
  abort_bad_arg_type(
    arg = rho_matrix,
    classes = c("numeric", "matrix", "array"),
    must_msg = "be a named correlation matrix or a single numeric value for all pairs"
  )
  if (any(rho_matrix < 0 | rho_matrix > 1)) {
    abort_bad_arg(
      arg = "rho_matrix",
      must = "have values between 0 and 1"
    )
  }
  # Handle rho input: convert scalar or vector to full matrix
  if (length(rho_matrix) == 1) {
    # If single value, create matrix with that value for all off-diagonals
    rho_matrix <- matrix(rho_matrix, nrow = n_vaccines, ncol = n_vaccines)
    diag(rho_matrix) <- 1 # Set diagonal to 1 (perfect self-correlation)
  } else if (is.vector(rho_matrix)) {
    # If vector, convert to symmetric matrix (more complex handling)
    rho_matrix <- .create_corr_matrix_from_vector(rho_matrix, n_vaccines)
  } else if (any(dim(rho_matrix) != n_vaccines) | !isSymmetric(rho_matrix)) {
    abort_bad_arg(
      arg = "rho_matrix",
      must = "be a symetric matrix of dimension, the size of immunity_vector"
    )
  }

  # Calculate overall immunity using inclusion-exclusion principle
  overall_immunity <- 0
  # Iterate over all non-empty subsets of vaccines (k from 1 to n)
  for (k in seq_len(n_vaccines)) {
    # Get all combinations of indices for subsets of size k
    subsets <- utils::combn(n_vaccines, k, simplify = FALSE)
    # Sum the probability of intersection for each subset
    sum_intersections <- sum(
      subsets |>
        sapply(\(subset) {
          # Calculate joint probability for this specific combination of vaccines
          .joint_prob_multiple(immunity_vector[subset], rho_matrix[subset, subset])
        })
    )

    # Alternate signs: + for odd k, - for even k
    overall_immunity <- overall_immunity + (-1)^(k + 1) * sum_intersections
  }
  overall_immunity
}

#' @title Calculate joint probability for multiple events
#' @description Calculate the joint probability of multiple events given their individual
#' probabilities and a correlation matrix.
#'
#' @inheritParams calculate_multi_immunity
#' @param probs `[numeric]` A numeric vector of probabilities, each value for an event
#'
#' @return Numeric value of the joint probability of all events
#'
#' @keywords internal
#'
.joint_prob_multiple <- function(probs, rho_matrix) {
  # For a single event, just return its probability
  n <- length(probs)
  if (n == 1) {
    return(probs)
  }

  # For two events, use the standard method
  if (n == 2) {
    return(.joint_prob(probs[1], probs[2], rho_matrix[1, 2]))
  }

  # For > 2 events: This becomes complex.
  # A practical approximation: assume we can build up pairwise
  # This is a simplification but reasonable for your application
  current_joint <- .joint_prob(probs[1], probs[2], rho_matrix[1, 2])

  for (i in 3:n) {
    # Correlate the existing joint probability with the next vaccine
    # Estimate correlation between (I1 and I2) and I3
    rho_estimate <- mean(c(rho_matrix[1:(i - 1), i])) # Average correlation
    current_joint <- .joint_prob(current_joint, probs[i], rho_estimate)
  }

  current_joint
}


#' @title Calculate joint probability of two correlated events
#' @description Calculate P(A and B) for two events with correlation `rho` as follows:
#' P(A and B) = P(A)P(B) + rho sqrt(P(A)(1 - P(A))P(B)(1 - P(B)))
#'
#' @param p_a `[numeric]` Probability of event A.
#' @param p_b `[numeric]` Probability of event B.
#' @param rho `[numeric]` Correlation coefficient between A and B (-1 <= rho <= 1).
#'
#' @return Numeric. The joint probability P(A and B).
#'
#' @keywords internal
#'
.joint_prob <- function(p_a, p_b, rho) {
  # # Input validation # Validation done in top functions already
  # if (!all(is.finite(c(p_a, p_b, rho)))) {
  #   abort_bad_arg(
  #     arg = "p_a, p_b and rho",
  #     must = "be non-NA numeric values/vectors"
  #   )
  # }
  # if (any(c(p_a, p_b) < 0 | any(c(p_a, p_b) > 1))) {
  #   abort_bad_arg(
  #     arg = "p_a and p_b",
  #     must = "have values between 0 and 1"
  #   )
  # }
  # if (rho < -1 | rho > 1) {
  #   abort_bad_arg(
  #     arg = "rho",
  #     must = "have values between -1 and 1"
  #   )
  # }

  # Calculate covariance term
  cov_ab <- rho * sqrt(p_a * (1 - p_a) * p_b * (1 - p_b))
  # Calculate and constrain joint probability
  p_a_and_b <- p_a * p_b + cov_ab
  pmin(pmax(p_a_and_b, max(0, p_a + p_b - 1)), min(p_a, p_b))
}

#' @title Create correlation matrix from vector
#' @description Create a correlation matrix from a vector of correlations.
#'
#' @param rho_vector `[numeric]` The upper triangle of a correlation matrix, supplied column-wise.
#' Its length should be equal to the total number of unique pairs of `n` events which is `n(n-1)/2`.
#' The values should be each event correlation with all events it's not correlated yet. For example,
#' for `n = 4` we should have `rho_vector = [corr12, corr13, corr14, corr23, corr24, corr34]`.
#' @param n `[numeric(1)]` A numeric value representing the matrix size/the number of events.
#'
#' @return A correlation matrix of dimension `n x n`.
#'
#' @keywords internal
#'
.create_corr_matrix_from_vector <- function(rho_vector, n) {
  if (length(rho_vector) != (n * (n - 1) / 2)) {
    abort_bad_arg(
      arg = "rho_vector size",
      must = "match the number of unique pairs of events n"
    )
  }
  # Create an empty correlation matrix
  corr_matrix <- matrix(0, nrow = n, ncol = n)
  diag(corr_matrix) <- 1 # Set diagonal to 1 (perfect self-correlation)

  k <- 0
  for (i in seq_len(n - 1)) {
    corr_matrix[i, (i + 1):n] <- corr_matrix[(i + 1):n, i] <- rho_vector[(k + 1):(k + n - i)]
    k <- k + n - i
  }

  corr_matrix
}
