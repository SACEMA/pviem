# Routine immunization data
ri_data <- tidyr::expand_grid(dist_code = c("D0", "D1", "D2", "D3", "D4"), year = 2015:2016) |>
  dplyr::mutate(
    VaxA0 = c(200, 500, 100, 400, 100, 300, 300, 500, 500, 500),
    VaxA1 = c(400, 400, 400, 400, 500, 500, 200, 100, 100, 100),
    VaxB1 = c(100, 500, 500, 200, 500, 100, 200, 300, 100, 300),
    VaxB2 = c(300, 100, 300, 500, 500, 200, 400, 400, 400, 100),
    live_births = c(100, 300, 200, 200, 200, 400, 400, 200, 100, 300)
  )
# Neighbourhood named list
neighbors <- list(
  D0 = list(c('D1', 'D2', 'D3'), 'D4'),
  D1 = list('D0', c('D2', 'D3'), 'D4'),
  D2 = list(c('D0', 'D4'), c('D1', 'D3')),
  D3 = list('D0', c('D1', 'D2'), 'D4'),
  D1 = list('D2', 'D0', c('D1', 'D3'))
)
## Neighbourhood is constructed from the following configuration
##    D1
##    D0 D3
## D4 D2

#' Deal with extra doses
handle_extra_doses(
  ri_data = ri_data,
  neighbors = neighbors,
  max_level = 3,
  hed_assumption = 'redistribute'
)
