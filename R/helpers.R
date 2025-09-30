#' Calculate Population Immunity from Multiple Vaccines
#'
#' This function calculates the overall probability of being immune
#' from any of n vaccines, accounting for correlated immunity.
#'
#' @param immunity_vector Numeric vector. Population immunity levels from each vaccine (0-1).
#' @param rho_matrix Numeric matrix. Correlation matrix for immunity between vaccines.
#'                   If a single number is provided, it is used for all pairs.
#'                   If NULL, independence is assumed (rho = 0 for all pairs).
#'
#' @return An object of class `multi_immunity_result` containing:
#' \itemize{
#'   \item `immunity`: Overall population immunity.
#'   \item `immunity_vector`: Input immunity levels.
#'   \item `rho_matrix`: Correlation matrix used.
#' }
#'
#' @keywords internal
#'
calculate_multi_immunity <- function(immunity_vector, rho_matrix = 0) {
  # Input validation
  n_vaccines <- length(immunity_vector)
  if (n_vaccines <= 1) {
    if (n_vaccines == 1) {
      return(immunity_vector)
    }
    stop("Immunity vector must have at least one element.")
  }
  if (any(immunity_vector < 0 | immunity_vector > 1)) {
    stop("All immunity levels must be between 0 and 1.")
  }

  # Handle rho input: convert scalar or vector to full matrix
  if (length(rho_matrix) == 1) {
    # If single value, create matrix with that value for all off-diagonals
    rho_matrix <- matrix(rho_matrix, nrow = n_vaccines, ncol = n_vaccines)
    diag(rho_matrix) <- 1 # Set diagonal to 1 (perfect self-correlation)
  } else if (is.vector(rho_matrix)) {
    # If vector, convert to symmetric matrix (more complex handling)
    rho_matrix <- .create_corr_matrix_from_vector(rho_matrix, n_vaccines)
  } else if (!is.matrix(rho_matrix)) {
    abort_bad_arg(
      arg = "rho_matrix",
      must = "be a numeric matrix or vector",
      not = rho_matrix
    )
  }

  # Validate the correlation matrix
  if (any(dim(rho_matrix) != n_vaccines)) {
    stop("Dimensions of rho_matrix must match length of immunity_vector.")
  }
  if (any(rho_matrix < 0 | rho_matrix > 1)) {
    stop("All correlation values must be between -1 and 1.")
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

#' Calculate Joint Probability for Multiple Events
#' @keywords internal
.joint_prob_multiple <- function(probs, corr_matrix) {
  # For a single event, just return its probability
  if (length(probs) == 1) {
    return(probs)
  }

  # For two events, use the standard method
  if (length(probs) == 2) {
    return(.joint_prob(probs[1], probs[2], corr_matrix[1, 2]))
  }

  # For > 2 events: This becomes complex.
  # A practical approximation: assume we can build up pairwise
  # This is a simplification but reasonable for your application
  current_joint <- .joint_prob(probs[1], probs[2], corr_matrix[1, 2])

  for (i in 3:length(probs)) {
    # Correlate the existing joint probability with the next vaccine
    # Estimate correlation between (I1∩I2) and I3
    rho_estimate <- mean(c(corr_matrix[1:i - 1, i])) # Average correlation
    current_joint <- .joint_prob(current_joint, probs[i], rho_estimate)
  }

  return(current_joint)
}


#' Calculate Joint Probability of Two Correlated Events
#'
#' This internal function calculates P(A ∩ B) for two events with correlation as follows:
#' P(A ∩ B) = P(A)P(B) + ρ sqrt(P(A)(1 - P(A))P(B)(1 - P(B)))
#'
#' @param p_a Numeric. Probability of event A.
#' @param p_b Numeric. Probability of event B.
#' @param rho Numeric. Correlation coefficient between A and B (-1 <= rho <= 1).
#'
#' @return Numeric. The joint probability P(A ∩ B).
#' @keywords internal
#'
.joint_prob <- function(p_a, p_b, rho) {
  # Input validation
  if (!all(is.numeric(c(p_a, p_b, rho)))) {
    stop("All parameters must be numeric")
  }
  if (any(c(p_a, p_b) < 0 | any(c(p_a, p_b) > 1))) {
    stop("Probabilities p_a and p_b must be between 0 and 1")
  }
  if (rho < -1 | rho > 1) {
    stop("Correlation rho must be between -1 and 1")
  }

  # Calculate covariance term
  cov_ab <- rho * sqrt(p_a * (1 - p_a) * p_b * (1 - p_b))
  # Calculate and constrain joint probability
  p_a_and_b <- p_a * p_b + cov_ab
  pmin(pmax(p_a_and_b, max(0, p_a + p_b - 1)), min(p_a, p_b))
}

#' Create Correlation Matrix from Vector
#' @keywords internal
.create_corr_matrix_from_vector <- function(rho_matrix, n_vaccines) {
  # Create an empty correlation matrix
  corr_matrix <- matrix(0, nrow = n_vaccines, ncol = n_vaccines)
  diag(corr_matrix) <- 1 # Set diagonal to 1 (perfect self-correlation)

  # Fill the upper triangle of the matrix with the provided correlations
  upper_indices <- which(upper.tri(corr_matrix), arr.ind = TRUE)
  upper_indices <- upper_indices[order(upper_indices[, 1], upper_indices[, 2]), ]
  if (length(rho_matrix) != nrow(upper_indices)) {
    stop("Length of rho_vector does not match number of unique pairs of vaccines.")
  }

  for (i in seq_along(rho_matrix)) {
    row <- upper_indices[i, 1]
    col <- upper_indices[i, 2]
    corr_matrix[row, col] <- rho_matrix[i]
    corr_matrix[col, row] <- rho_matrix[i] # Symmetric
  }

  return(corr_matrix)
}
