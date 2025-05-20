#' Get a district's neighbors
#'
#' Compute the neighbors of a given district up to a certain level.
#'
#' @param district A character string representing the district (district code) which neighbors to retrieve.
#' @param l1_neighbors A named list of the direct (level 1 neighbors) neighbors for each district.
#'  The names of the list should be the district codes and the values should be vectors of neighboring district codes.
#' @param level An integer representing the level to which to retrieve neighbors. Default is `Inf`
#'  meaning to the maximum level. We have the same behavior as `Inf` when the specified level cannot be reached for
#'  the given district.
#'
#' @return A list where each element is a vector of district codes representing the neighbors for the given district
#'  up to the specified/maximum level. The nth element is the level n neighbors.
#'
#' @details
#' The function retrieves the neighbors for the given district recursively in the `l1_neighbors` list up to a
#' specified/maximum level.
#'
#' @note
#' A district A is considered a level 1 neighbor of district B if they share a border. For level 2 or higher,
#' the function recursively retrieves neighbors of the previous level neighbors. This is done such that a given
#' district is not included in its own list of neighbors and a neighbor does not in more than one level. For each
#' district, the neighbors retrieving stops when there are no more neighbors to retrieve or the maximum level is reached.
#'
#' @noRd
#'
get_neighbors_per_level <- function(district, l1_neighbors, level = Inf) {
  # Get neighbors for the given district
  neighbors <- l1_neighbors[[district]]
  level_neighbors <- list(neighbors)
  exclude <- c(district, neighbors)

  # Recursively get neighbors for each neighbor
  i <- 1
  while (i < level) {
    i <- i + 1
    neighbors <- l1_neighbors[neighbors] |>
      unlist() |> unique() |> setdiff(exclude)
    if (length(neighbors) == 0)
      break
    level_neighbors[[i]] <- neighbors
    exclude <- unique(c(exclude, neighbors))
  }
  level_neighbors
}

#' Get all districts neighbors
#'
#' Retrieve the neighbors for each district in a shapefile up to a specified level.
#'
#' @param shapefile A shapefile object containing district geometries as a `sf` object.
#' @param dcolname A character string representing the column name for districts code in the shapefile.
#' @param level An integer representing the level to which to retrieve neighbors. Default is `Inf`
#'  meaning to the maximum level. We have the same behavior as `Inf` when the specified level cannot be reached for
#'  the given district.
#'
#' @return A list named by the district codes where the corresponding value is a list of vectors of district codes
#' representing the neighbors for the district up to the specified/maximum level.
#'
#' @details
#' The function retrieves the direct neighbors for each district in the `shapefile` object and then recursively retrieves
#' the subsequent level neighbors recursively up to the specified/maximum level.
#'
#' @note
#' A district A is considered a level 1 neighbor of district B if they share a border. For level 2 or higher,
#' the function recursively retrieves neighbors of the previous level neighbors. This is done such that a given
#' district is not included in its own list of neighbors and a neighbor does not in more than one level. For each
#' district, the neighbors retrieving stops when there are no more neighbors to retrieve or the maximum level is reached.
#'
#' @export
#'
get_neighbors <- function(shapefile, dcolname, level = Inf) {
  districts <- shapefile[[dcolname]]

  neighbors <- shapefile %>%
    spdep::poly2nb() %>%
    lapply(\(item) districts[item])
  names(neighbors) <- districts

  neighbors_per_level <- districts %>%
    sapply(\(district) get_neighbors_per_level(district, neighbors, level),
           simplify = FALSE, USE.NAMES = TRUE)
}
