test_that("multiplication works", {
  grid <- sf::st_make_grid(n = c(3, 3), cellsize = c(1, 1), offset = c(0, 0))
  shapefile <- sf::st_sf(
    ID = 0:8,
    name = paste0("D", 0:8), # Example values
    geometry = grid[1:9]
  )
  neighbors <- list(
    D0 = list(c('D1', 'D2', 'D3'), 'D4'),
    D1 = list('D0', c('D2', 'D3'), 'D4'),
    D2 = list(c('D0', 'D4'), c('D1', 'D3')),
    D3 = list(c('D0', 'D4'), c('D1', 'D2')),
    D4 = list(c('D2', 'D3'), 'D0', 'D1')
  )

  expect_snapshot(get_neighbors(shapefile, 'name'))
})
