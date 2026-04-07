test_that("get_neighbors works", {
  grid <- sf::st_make_grid(n = c(3, 3), cellsize = c(1, 1), offset = c(0, 0))
  shapefile <- sf::st_sf(
    admin1 = rep(paste0("P", 1:3), each = 3),
    admin2 = rep(paste0("D", 1:3), times = 3),
    geometry = grid[1:9]
  )

  expect_error(
    get_neighbors(shapefile, c('admin1', 'admin2'), "unused"),
    regexp = "\\bmust be empty\\b.*\\bunused\\b",
    class = 'pviem_unused_arg_error'
  )
  expect_error(
    get_neighbors(shapefile, unused_arg = c('admin1', 'admin2')),
    regexp = "\\bmust be empty\\b.*\\bunused_arg\\b",
    class = 'pviem_unused_arg_error'
  )
  expect_error(
    get_neighbors(shapefile, admin_cols = c('admin1', 'admin2')),
    regexp = "same length as",
    class = "pviem_bad_arg_error"
  )
  lifecycle::expect_deprecated(
    get_neighbors(shapefile, dcolname = c('admin1')),
    regexp = "dcolname"
  )
  lifecycle::expect_deprecated(
    get_neighbors(shapefile, admin_cols = c('admin1'), level = 2),
    regexp = "level"
  )

  expect_snapshot(with_config(
    list(admin = c('province', 'district')),
    get_neighbors(shapefile, admin_cols = c('admin1', 'admin2'))
  ))
})
