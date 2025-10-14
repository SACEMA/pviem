# Doses ratio calculation works

    Code
      waldo::compare(doses %>% left_join(live_births, by = c("dist_code", "year")) %>%
        mutate(dose1 = dose1 / live_births, dose2 = dose2 / live_births),
      compute_doses_ratio(doses, live_births, sample_pair))
    Output
      `class(old)`: "data.frame"             
      `class(new)`: "data.table" "data.frame"

# Bootstrapping doses works

    Code
      impute_missing_doses(doses, doses_ratio, sample_pair, imputation_mode = "stochastic",
        sample_mode = "uniform")
    Output
          dist_code  year dose1 dose2 live_births
             <char> <int> <num> <num>       <num>
       1:        D1  2014    50    30         100
       2:        D1  2015    60    80         120
       3:        D1  2016    65    40         130
       4:        D1  2017    70    43         140
       5:        D2  2014    48    50          80
       6:        D2  2015     0    60           0
       7:        D2  2016    90    70         150
       8:        D2  2017   100    50         160
       9:        D3  2014     0     0          50
      10:        D3  2015   110    90         110
      11:        D3  2016    37     0         120
      12:        D3  2017    40    60         130

---

    Code
      impute_missing_doses(doses, doses_ratio, sample_pair, imputation_mode = "stochastic",
        sample_mode = "position")
    Output
          dist_code  year dose1 dose2 live_births
             <char> <int> <num> <num>       <num>
       1:        D1  2014    50    30         100
       2:        D1  2015    60    80         120
       3:        D1  2016    65    40         130
       4:        D1  2017    70    43         140
       5:        D2  2014    48    50          80
       6:        D2  2015     0    60           0
       7:        D2  2016    90    70         150
       8:        D2  2017   100    50         160
       9:        D3  2014     0     0          50
      10:        D3  2015   110    90         110
      11:        D3  2016   120     0         120
      12:        D3  2017    40    60         130

---

    Code
      impute_missing_doses(doses, doses_ratio, sample_pair, imputation_mode = "stochastic",
        sample_mode = "gaussian")
    Output
          dist_code  year dose1 dose2 live_births
             <char> <int> <num> <num>       <num>
       1:        D1  2014    50    30         100
       2:        D1  2015    60    80         120
       3:        D1  2016    65    40         130
       4:        D1  2017    70    43         140
       5:        D2  2014    50    50          80
       6:        D2  2015     0    60           0
       7:        D2  2016    90    70         150
       8:        D2  2017   100    50         160
       9:        D3  2014     0     0          50
      10:        D3  2015   110    90         110
      11:        D3  2016    37     0         120
      12:        D3  2017    40    60         130

---

    Code
      waldo::compare(impute_missing_doses(doses, doses_ratio, sample_pair,
        imputation_mode = "deterministic", sample_mode = "mean"),
      impute_missing_doses(doses, doses_ratio, sample_pair, imputation_mode = "custom",
        sample_mode = function(r, na_idx, notnull_idx) mean(r[notnull_idx])))
    Output
      v No differences

---

    Code
      waldo::compare(impute_missing_doses(doses, doses_ratio, sample_pair,
        imputation_mode = "deterministic"), impute_missing_doses(doses, doses_ratio,
        sample_pair, imputation_mode = "deterministic", sample_mode = "mean"))
    Output
      v No differences

---

    Code
      waldo::compare(withr::with_preserve_seed(impute_missing_doses(doses,
        doses_ratio, sample_pair, imputation_mode = "stochastic")), withr::with_preserve_seed(
        impute_missing_doses(doses, doses_ratio, sample_pair, imputation_mode = "stochastic",
          sample_mode = "uniform")))
    Output
      v No differences

---

    Code
      waldo::compare(dplyr::left_join(doses, live_births, by = c("dist_code", "year")),
      impute_missing_doses(doses, doses_ratio, sample_pair, imputation_mode = "custom",
        sample_mode = function(r, na_idx, notnull_idx) mean(r[notnull_idx])),
      max_diffs = Inf)
    Output
      `class(old)`: "data.frame"             
      `class(new)`: "data.table" "data.frame"
      
      old vs new
                  dose1 dose2
        old[1, ]     50    30
        old[2, ]     60    80
      - old[3, ]     NA    40
      + new[3, ]     65    40
      - old[4, ]     70    NA
      + new[4, ]     70    59
      - old[5, ]     NA    50
      + new[5, ]     49    50
        old[6, ]      0    60
        old[7, ]     90    70
        old[8, ]    100    50
        old[9, ]      0     0
        old[10, ]   110    90
      - old[11, ]    NA     0
      + new[11, ]    78     0
        old[12, ]    40    60
      
      `old$dose1`: 50.0 60.0   NA 70.0   NA 0.0 90.0 100.0 0.0 110.0   NA 40.0
      `new$dose1`: 50.0 60.0 65.0 70.0 49.0 0.0 90.0 100.0 0.0 110.0 78.0 40.0
      
      `old$dose2[1:7]`: 30.0 80.0 40.0   NA 50.0 60.0 70.0
      `new$dose2[1:7]`: 30.0 80.0 40.0 59.0 50.0 60.0 70.0

