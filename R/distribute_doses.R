#' Distribute doses by allocating the number of babies who have received a given number of doses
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
distribute_doses = function(doses, pop_size = NULL, dd_assumption = c("organised", "random")) {
  dd_assumption = match.arg(dd_assumption)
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

