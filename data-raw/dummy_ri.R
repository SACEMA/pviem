library(dplyr)

make_dummy_ri <- function(births,
                         vaccines = c("OPV", "IPV"),
                         n_doses = c(2, 2), first_idx = c(0, 1),
                         na_rate = 0.2, seed = 42) {
  set.seed(seed)

  # Base dataframe
  df <- births %>% arrange(dist_code, year)
  n <- nrow(df)

  # Define vaccine dose names
  vax_doses <- sapply(1:length(vaccines), function(i) {
    paste0(vaccines[i], first_idx[i] + 1:n_doses[i] - 1)
  }, simplify = FALSE, USE.NAMES = TRUE) |> stats::setNames(vaccines)

  # Simulate dose counts: assume each dose is 50–120% of live_births
  compute_doses <- \(ref) as.integer(df[[ref]] * runif(n, 0.5, 1.2))
  for (doses in vax_doses) {
    k = 0
    for (dose in doses) {
      df[[dose]] <- compute_doses(if (k == 0) "live_births" else doses[k])
      k <- k + 1
    }
    # Inject missing values
    for (dose in doses) {
      missing_idx <- sample(seq_len(n), size = floor(na_rate * n))
      df[[dose]][missing_idx] <- NA
    }

  }

  df %>%
    select(dist_code, year, all_of(vax_doses |> unname() |> unlist())) %>%
    arrange(dist_code, year)
}

#------ Generate and save dummy routine immunization data
load_dummy_data("dummy_births")
dummy_ri <- make_dummy_ri(dummy_births)

path <- "data-raw/dummy_ri.csv"
write.csv(dummy_ri, path, row.names = FALSE)

usethis::use_data(dummy_ri, overwrite = TRUE, compress = "xz")
