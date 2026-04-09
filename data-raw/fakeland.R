make_fake_country <- function(n_admin2 = 40, n_admin1 = 6, seed = 123) {
  set.seed(seed)

  # 1. Define fake country border (in projected space)
  border <- sf::st_polygon(list(matrix(
    c(
      c(0, 0, 200000, 50000, 400000, 80000, 600000, 80000, 800000),
      c(50000, 1000000, 0, 900000, 400000, 800000, 400000, 800000, 500000),
      c(600000, 800000, 300000, 700000, 100000, 500000, 0, 0)
    ) -
      300000,
    ncol = 2,
    byrow = TRUE
  ))) %>%
    sf::st_sfc(crs = 3857)

  # 2. Sample points and build Voronoi polygons for admin-2
  pts <- sf::st_sample(border, size = n_admin2)
  admin2_sf <- sf::st_collection_extract(sf::st_voronoi(sf::st_union(pts))) %>%
    sf::st_sf(geometry = .) %>%
    sf::st_intersection(border) %>%
    dplyr::mutate(admin2_id = dplyr::row_number())

  # 3. Build adjacency matrix and graph
  adj_list <- sf::st_touches(admin2_sf)
  g <- igraph::graph_from_adj_list(adj_list, mode = "all")
  province_groups <- igraph::cluster_walktrap(g)
  membership_vec <- igraph::cut_at(province_groups, no = n_admin1)

  membership_df <- dplyr::tibble(
    admin2_id = admin2_sf$admin2_id,
    cluster_id = as.integer(factor(membership_vec)),
    admin1_letter = LETTERS[cluster_id],
    admin1_code = paste0("PR_", admin1_letter),
    admin1_name = paste("Province", admin1_letter)
  )

  # 3. Assign back to admin2 data
  admin2_sf %>%
    dplyr::left_join(membership_df, by = "admin2_id") %>%
    dplyr::arrange(admin1_letter, admin2_id) %>%
    dplyr::group_by(admin1_letter) %>%
    dplyr::mutate(
      admin2_code = paste0(admin1_letter, sprintf("%02d", dplyr::row_number())),
      admin2_name = paste("District", dplyr::row_number(), "of", admin1_name)
    ) %>%
    dplyr::ungroup() %>%
    dplyr::mutate(country = "Fakeland") %>%
    dplyr::select(country, admin1_code, admin1_name, admin2_code, admin2_name, geometry) %>%
    sf::st_transform(4326) # back to geographic for export
}

#------ Generate and save fake country shapefile
fakeland <- make_fake_country(n_admin2 = 40, n_admin1 = 6, seed = 279) # 279, 173, 41

sf::st_write(fakeland, "data-raw/fakeland.geojson", delete_dsn = TRUE)

usethis::use_data(fakeland, overwrite = TRUE, compress = "xz")
