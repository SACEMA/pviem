# Doses ratio calculation works

    Code
      waldo::compare(doses %>% left_join(live_births, by = c("dist_code", "year")) %>%
        mutate(dose1 = dose1 / live_births, dose2 = dose2 / live_births),
      compute_doses_ratio(doses, live_births, sample_pair))
    Output
      v No differences

# Bootstrapping doses works

    Code
      set.seed(123)
      impute_missing_doses(doses, doses_ratio, sample_pair, imputation_mode = "stochastic",
        sample_mode = "uniform")
    Output
      # A tibble: 12 x 5
         dist_code  year dose1 dose2 live_births
         <chr>     <int> <dbl> <dbl>       <dbl>
       1 D1         2014    50    30         100
       2 D1         2015    60    80         120
       3 D1         2016    65    40         130
       4 D1         2017    70    43         140
       5 D2         2014    48    50          80
       6 D2         2015     0    60           0
       7 D2         2016    90    70         150
       8 D2         2017   100    50         160
       9 D3         2014     0     0          50
      10 D3         2015   110    90         110
      11 D3         2016    37     0         120
      12 D3         2017    40    60         130

