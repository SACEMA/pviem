#' Get all districts neighbors
#'
#' Retrieve the neighbors for each district in a shapefile up to a specified level.
#'
#' @inherit get_neighbors_per_level
#' @param shapefile `[st::sf(1)]` A shapefile object containing district geometries as a `sf` object.
#' @param dcolname `[character(1)]` `r lifecycle::badge("deprecated")`. This argument is deprecated.
#' Please use the `admin_cols` argument instead.
#' @param admin_cols `[character]` A character vector of column names in the shapefile to be used for
#' identifying the administrative units. The number of columns should be the same as the number of
#' administrative columns defined `admin` in [setup_pviem()] and in the same order. For example,
#' if the administrative columns defined in [setup_pviem()] are `admin1` and `admin2`, then `admin_cols`
#' should be a character vector of length 2 containing the column names in the shapefile that correspond
#' to `admin1` and `admin2` respectively.
#' @param level `[integer(1)]` `r lifecycle::badge("deprecated")`. This argument is deprecated.
#' Please use the `max_level` argument instead.
#' @param max_level `[integer(1)]` An integer specifying the maximum neighbor distance (in levels of
#' adjacency) to retrieve. Default is `Inf` meaning to the maximum level possible. We have the same
#' behavior as `Inf` when the specified level cannot be reached for the given district.
#'
#' @return A list named by the district codes where the corresponding value is a list of vectors of
#' district codes representing the neighbors for the district up to the specified/maximum level.
#'
#' @details
#' The function retrieves the direct neighbors for each administrative unit in the `shapefile`
#' object and then retrieves the subsequent level neighbors recursively up to the
#' specified/maximum level.
#'
#' @export
#'
get_neighbors <- function(
  shapefile,
  dcolname = deprecated(),
  admin_cols = dcolname,
  level = deprecated(),
  max_level = if (lifecycle::is_present(level)) level else Inf
) {
  if (lifecycle::is_present(dcolname)) {
    lifecycle::deprecate_warn(
      when = "0.2.0", # The version the argument was deprecated
      what = "get_neighbors(dcolname)", # What is deprecated
      with = "get_neighbors(admin_cols)" # Guidance
    )
  }
  if (lifecycle::is_present(level)) {
    lifecycle::deprecate_warn(
      when = "0.2.0",
      what = "get_neighbors(level)",
      with = "get_neighbors(max_level)"
    )
  }
  if (length(admin_cols) != length(pviem_env$col_map$admin)) {
    abort_bad_arg(
      arg = "'admin_cols'",
      must = sprintf(
        "have the same length as the number of administrative columns defined in 'admin'
        in setup_pviem() which is %d; not %d.",
        length(pviem_env$col_map$admin),
        length(admin_cols)
      )
    )
  }
  # shapefile$admin_id__ <- .join_admin_cols(shapefile, admin_cols = admin_cols)
  admin_units <- .join_admin_cols(shapefile, admin_cols = admin_cols)

  neighbors <- shapefile |>
    spdep::poly2nb() |>
    lapply(\(item) admin_units[item])
  names(neighbors) <- admin_units

  admin_units |>
    sapply(\(admin_unit) get_neighbors_per_level(admin_unit, neighbors, max_level), simplify = FALSE, USE.NAMES = TRUE)
}


#' Get a district's neighbors
#'
#' Compute the neighbors of a given district up to a certain level.
#'
#' @param admin_unit `[character(1)]` A string representing the district (district code) which neighbors to retrieve.
#' @param l1_neighbors `[character(1) = vector]` A named list of the direct (level 1 neighbors) neighbors for each district.
#'  The names of the list should be the district codes and the values should be vectors of neighboring district codes.
#' @param max_level `[integer(1)]` An integer representing the maximum level to which to retrieve neighbors. Default is `Inf`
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
get_neighbors_per_level <- function(admin_unit, l1_neighbors, max_level = Inf) {
  # Get neighbors for the given district
  neighbors <- l1_neighbors[[admin_unit]]
  level_neighbors <- list(neighbors)
  exclude <- c(admin_unit, neighbors)

  # Recursively get neighbors for each neighbor
  i <- 1
  while (i < max_level) {
    i <- i + 1
    neighbors <- (l1_neighbors[neighbors] |> unlist() |> unique()) %//% exclude
    if (length(neighbors) == 0) {
      break
    }
    level_neighbors[[i]] <- neighbors
    exclude <- unique(c(exclude, neighbors))
  }
  level_neighbors
}
