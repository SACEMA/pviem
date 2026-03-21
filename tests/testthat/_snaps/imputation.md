# Doses ratio calculation works (compute_doses_ratio)

    Code
      waldo::compare(doses_lb %>% mutate(dose1 = dose1 / live_births, dose2 = dose2 /
        live_births), compute_doses_ratio(doses_lb, sample_pair = sample_pair))
    Output
      `class(old)`: "data.frame"             
      `class(new)`: "data.table" "data.frame"

---

    Code
      waldo::compare(doses_lb %>% mutate(dose1 = dose1 / live_births) %>% select(
        -dose2), compute_doses_ratio(doses_lb, sample_pair = sample_pair["dose1"]))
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
       2:        D2  2014    48    50          80
       3:        D3  2014     0     0          50
       4:        D1  2015    60    80         120
       5:        D2  2015     0    60           0
       6:        D3  2015   110    90         110
       7:        D1  2016    65    40         130
       8:        D2  2016    90    70         150
       9:        D3  2016    37     0         120
      10:        D1  2017    70    43         140
      11:        D2  2017   100    50         160
      12:        D3  2017    40    60         130

---

    Code
      impute_missing_doses(doses, doses_ratio, sample_pair, imputation_mode = "stochastic",
        sample_mode = "position")
    Output
          dist_code  year dose1 dose2 live_births
             <char> <int> <num> <num>       <num>
       1:        D1  2014    50    30         100
       2:        D2  2014    48    50          80
       3:        D3  2014     0     0          50
       4:        D1  2015    60    80         120
       5:        D2  2015     0    60           0
       6:        D3  2015   110    90         110
       7:        D1  2016    65    40         130
       8:        D2  2016    90    70         150
       9:        D3  2016   120     0         120
      10:        D1  2017    70    43         140
      11:        D2  2017   100    50         160
      12:        D3  2017    40    60         130

---

    Code
      impute_missing_doses(doses, doses_ratio, sample_pair, imputation_mode = "stochastic",
        sample_mode = "gaussian")
    Output
          dist_code  year dose1 dose2 live_births
             <char> <int> <num> <num>       <num>
       1:        D1  2014    50    30         100
       2:        D2  2014    50    50          80
       3:        D3  2014     0     0          50
       4:        D1  2015    60    80         120
       5:        D2  2015     0    60           0
       6:        D3  2015   110    90         110
       7:        D1  2016    65    40         130
       8:        D2  2016    90    70         150
       9:        D3  2016    37     0         120
      10:        D1  2017    70    43         140
      11:        D2  2017   100    50         160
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
      waldo::compare(arrange(doses_lb, dplyr::across(all_of(pviem_env$col_map$time))),
      impute_missing_doses(doses, doses_ratio, sample_pair, imputation_mode = "custom",
        sample_mode = function(r, na_idx, notnull_idx) mean(r[notnull_idx])),
      max_diffs = Inf)
    Output
      `class(old)`: "data.frame"             
      `class(new)`: "data.table" "data.frame"
      
      old vs new
                  dose1 dose2
        old[1, ]     50    30
      - old[2, ]     NA    50
      + new[2, ]     49    50
        old[3, ]      0     0
        old[4, ]     60    80
        old[5, ]      0    60
        old[6, ]    110    90
      - old[7, ]     NA    40
      + new[7, ]     65    40
        old[8, ]     90    70
      - old[9, ]     NA     0
      + new[9, ]     78     0
      - old[10, ]    70    NA
      + new[10, ]    70    59
        old[11, ]   100    50
        old[12, ]    40    60
      
      `old$dose1`: 50.0   NA 0.0 60.0 0.0 110.0   NA 90.0   NA 70.0 100.0 40.0
      `new$dose1`: 50.0 49.0 0.0 60.0 0.0 110.0 65.0 90.0 78.0 70.0 100.0 40.0
      
      `old$dose2[7:12]`: 40.0 70.0 0.0   NA 50.0 60.0
      `new$dose2[7:12]`: 40.0 70.0 0.0 59.0 50.0 60.0

---

    Code
      waldo::compare(impute_missing_doses(doses, doses_ratio, sample_pair,
        imputation_mode = "custom", sample_mode = function(r, na_idx, notnull_idx)
          mean(r[notnull_idx])), impute_missing_doses(doses_lb, doses_ratio,
        sample_pair, imputation_mode = "custom", sample_mode = function(r, na_idx,
          notnull_idx) mean(r[notnull_idx])), max_diffs = Inf)
    Output
      v No differences

