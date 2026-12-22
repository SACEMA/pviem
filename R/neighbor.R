#' @title Get all administrative units neighbors
#' @description Retrieve the neighbors for each administrative unit in a shapefile up to a specified level.
#'
#' @inheritParams commonParams
#' @param shapefile `[st::sf(1)]` A shapefile object containing administrative unit geometries as a `sf` object.
#' @param dcolname `[character(1)]` `r lifecycle::badge("deprecated")`. This argument is deprecated.
#' Please use the `admin_cols` argument instead.
#' @param admin_cols `[character]` A character vector of column names in the shapefile to be used for
#' identifying the administrative units. The number of columns should be the same as the number of
#' administrative columns defined `admin` in [config_pviem()] and in the same order. For example,
#' if the administrative columns defined in [config_pviem()] are `admin1` and `admin2`, then `admin_cols`
#' should be a character vector of length 2 containing the column names in the shapefile that correspond
#' to `admin1` and `admin2` respectively.
#' @param level `[integer(1)]` `r lifecycle::badge("deprecated")`. This argument is deprecated.
#' Please use the `max_level` argument instead.
#' @param max_level `[integer(1)]` An integer specifying the maximum neighbor distance (in levels of
#' adjacency) to retrieve. Default is `Inf` meaning to the maximum level possible. We have the same
#' behavior as `Inf` when the specified level cannot be reached for the given administrative unit.
#'
#' @return `[list<character(1) = list<character>>]` Named list specifying the list of neighboring
#' administrative units by level for each administrative unit in `shapefile` as a list of character
#' vectors. The names of the outer list are the administrative unit identifiers (constructed by
#' joining the columns specified in `admin_cols`) and the values are lists where each element
#' is a vector of neighboring administrative unit identifiers for a specific level up to the maximum
#' level defined by `max_level` or the maximum level possible if `max_level` is higher than the
#' maximum level possible. The nth element of the inner list corresponds to the level n neighbors.
#'
#' @details
#' The function retrieves the direct neighbors for each administrative unit in the `shapefile`
#' object and then retrieves the subsequent level neighbors recursively up to the
#' specified/maximum level.
#'
#' @examples
#' \dontshow{
#' # Save the current configuration before this example changes it.
#' # config_pviem() changes the configuration for the whole R session, so an
#' # example must give the user back the configuration they had before it ran.
#' .old_config <- get_pviem_config()
#' }
#' # Map the administrative columns of the bundled datasets
#' config_pviem(admin = c("prov_code", "dist_code"))
#'
#' # Neighbours by adjacency level, named by joining the administrative columns
#' admin_cols <- c("admin1_code", "admin2_code")
#' neighbors <- get_neighbors(fakeland, admin_cols = admin_cols)
#' neighbors[["PR_A:::A01"]]
#'
#' # Direct neighbours only
#' neighbors <- get_neighbors(fakeland, admin_cols = admin_cols, max_level = 1)
#' neighbors[["PR_A:::A01"]]
#'
#' # With a single administrative column
#' config_pviem(admin = "dist_code")
#' neighbors <- get_neighbors(fakeland, admin_cols = "admin2_code", max_level = 2)
#' neighbors[["A01"]]
#' \dontshow{
#' # Restore the user's configuration saved at the start of the example.
#' # Otherwise the configuration set above would stay active and may silently
#' # change the results or behaviour of any analysis run after this example.
#' do.call(config_pviem, .old_config)
#' }
#'
#' @seealso [handle_extra_doses()], [compute_immunity_samples()], [config_pviem()]
#'
#' @export
#'
get_neighbors <- function(
  shapefile,
  admin_cols = dcolname,
  dcolname = deprecated(),
  ...,
  level = deprecated(),
  max_level = if (lifecycle::is_present(level)) level else Inf
) {
  abort_unused_args()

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
        paste(
          "have the same length as the number of administrative columns defined in 'admin'",
          "argument of config_pviem() which is %d; not %d."
        ),
        length(pviem_env$col_map$admin),
        length(admin_cols)
      )
    )
  }
  admin_units <- .join_admin_cols(
    sf::st_drop_geometry(shapefile)[admin_cols],
    admin_cols = admin_cols
  )

  neighbors <- shapefile |>
    sf::st_touches() |>
    lapply(\(item) admin_units[item])
  names(neighbors) <- admin_units

  admin_units |>
    sapply(
      \(admin_unit) get_neighbors_per_level(admin_unit, neighbors, max_level),
      simplify = FALSE,
      USE.NAMES = TRUE
    )
}


#' @title Get an administrative unit's neighbors
#' @description Compute the neighbors of a given administrative unit up to a certain level.
#'
#' @inheritParams get_neighbors
#' @param admin_unit `[character(1)]` A string representing the administrative unit which
#' neighbors to retrieve.
#' @param l1_neighbors `[character(1) = vector]` A named list of the direct (level 1 neighbors) neighbors
#' for each administrative unit. The names of the list should be the administrative unit codes and the
#' values should be vectors of neighboring administrative unit codes.
#'
#' @return `[list<character>>]` A list where each element is a vector of administrative unit codes
#' representing the neighbors for the given administrative unit  up to the specified/maximum level. The
#' nth element is the level n neighbors.
#'
#' @details
#' The function retrieves the neighbors for the given administrative unit recursively in the `l1_neighbors`
#' list up to a specified/maximum level.
#'
#' @note
#' An administrative unit A is considered a level 1 neighbor of administrative unit B if they share a border.
#' For level 2 or higher, the function recursively retrieves neighbors of the previous level neighbors.
#' This is done such that a given administrative unit is not included in its own list of neighbors and a
#' neighbor does not in more than one level. For each administrative unit, the neighbors retrieving stops
#' when there are no more neighbors to retrieve or the maximum level is reached.
#'
#' @keywords internal
#'
get_neighbors_per_level <- function(admin_unit, l1_neighbors, max_level = Inf) {
  # Get neighbors for the given administrative unit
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
