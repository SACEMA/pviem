# compute_immunity_sample works

    Code
      waldo::compare(compute_immunity_sample(ri_data = ri_data, doses_ratio = doses_ratio,
        shift_prop = shift_prop, efficacy = efficacy, neighbors = neighbors,
        max_level = 2, sample_pair = sample_pair, imputation_mode = "deterministic",
        sample_mode = "mean", bandwidth = 1, zero.na = TRUE, shift_mode = "full",
        hed_assumption = "redistribute", dd_assumption = "organised", vax_imm_type = vax_imm_type,
        rho = 0, per_imm_type = TRUE, quiet = TRUE), compute_immunity_sample(ri_data = ri_data,
        doses_ratio = doses_ratio, shift_prop = shift_prop, efficacy = efficacy,
        neighbors = neighbors, max_level = 2, sample_pair = sample_pair,
        imputation_mode = "custom", sample_mode = function(r, na_idx, notnull_idx)
          mean(r[notnull_idx]), bandwidth = 1, zero.na = TRUE, shift_mode = "full",
        hed_assumption = "redistribute", dd_assumption = "organised", vax_imm_type = vax_imm_type,
        rho = 0, per_imm_type = TRUE, quiet = TRUE))
    Output
      v No differences

---

    Code
      waldo::compare(compute_immunity_sample(ri_data = ri_data, doses_ratio = doses_ratio,
        shift_prop = shift_prop, efficacy = efficacy, neighbors = neighbors,
        max_level = 2, sample_pair = sample_pair, imputation_mode = "deterministic",
        sample_mode = "mean", bandwidth = 1, zero.na = TRUE, shift_mode = "full",
        hed_assumption = "redistribute", dd_assumption = "organised", vax_imm_type = vax_imm_type,
        rho = 0, per_imm_type = FALSE, quiet = TRUE), compute_immunity_sample(
        ri_data = ri_data, doses_ratio = doses_ratio, shift_prop = shift_prop,
        efficacy = efficacy, neighbors = neighbors, max_level = 2, sample_pair = sample_pair,
        imputation_mode = "custom", sample_mode = function(r, na_idx, notnull_idx)
          mean(r[notnull_idx]), bandwidth = 1, zero.na = TRUE, shift_mode = "full",
        hed_assumption = "redistribute", dd_assumption = "organised", vax_imm_type = vax_imm_type,
        rho = 0, per_imm_type = FALSE, quiet = TRUE))
    Output
      v No differences

---

    Code
      dplyr::tibble(compute_immunity_sample(ri_data = ri_data, doses_ratio = doses_ratio,
        shift_prop = shift_prop, efficacy = efficacy, neighbors = neighbors,
        max_level = 2, sample_pair = sample_pair, imputation_mode = "stochastic",
        sample_mode = "gaussian", bandwidth = 1, zero.na = TRUE, shift_mode = "full",
        hed_assumption = "redistribute", dd_assumption = "organised", vax_imm_type = vax_imm_type,
        rho = 0, per_imm_type = FALSE, quiet = TRUE))
    Output
      # A tibble: 24 x 7
         dist_code  year serotype vaccine immunity_level zero_dose live_births
         <chr>     <int> <chr>    <chr>            <dbl>     <dbl>       <dbl>
       1 D0         2015 Sero1    VaxA             0.531     0             400
       2 D1         2015 Sero1    VaxA             0.629     0             350
       3 D2         2015 Sero1    VaxA             0.386     0.42          300
       4 D0         2015 Sero2    VaxA             0.677     0             400
       5 D1         2015 Sero2    VaxA             0.771     0             350
       6 D2         2015 Sero2    VaxA             0.468     0.42          300
       7 D0         2016 Sero1    VaxA             0.253     0.556         450
       8 D1         2016 Sero1    VaxA             0.495     0.25          400
       9 D2         2016 Sero1    VaxA             0.295     0.5           400
      10 D0         2016 Sero2    VaxA             0.253     0.556         450
      # i 14 more rows

---

    Code
      dplyr::tibble(compute_immunity_samples(n_samples = 2, ri_data = ri_data,
        live_births = live_births, birth_seasonality = birth_seasonality, vs_info = vs_info,
        efficacy = efficacy, neighbors = neighbors, max_level = 2, sample_pair = sample_pair,
        imputation_mode = "stochastic", sample_mode = "position", bandwidth = 1,
        zero.na = TRUE, shift_mode = "full", hed_assumption = "redistribute",
        dd_assumption = "organised", vax_imm_type = vax_imm_type, rho = 0,
        per_imm_type = TRUE, quiet = TRUE, seed = 42))
    Condition
      Warning:
      package 'future' was built under R version 4.5.2
    Output
      # A tibble: 48 x 7
         dist_code  year serotype type    immunity_level live_births sample
         <chr>     <int> <chr>    <chr>            <dbl>       <dbl>  <int>
       1 D0         2015 Sero1    mucosal          0.531         400      1
       2 D0         2015 Sero1    humoral          0.809         400      1
       3 D1         2015 Sero1    mucosal          0.629         350      1
       4 D1         2015 Sero1    humoral          0.890         350      1
       5 D2         2015 Sero1    mucosal          0.386         300      1
       6 D2         2015 Sero1    humoral          0.775         300      1
       7 D0         2015 Sero2    mucosal          0.677         400      1
       8 D0         2015 Sero2    humoral          0.854         400      1
       9 D1         2015 Sero2    mucosal          0.771         350      1
      10 D1         2015 Sero2    humoral          0.924         350      1
      # i 38 more rows

---

    Code
      dplyr::tibble(compute_immunity_samples(n_samples = 2, ri_data = ri_data,
        live_births = live_births, birth_seasonality = birth_seasonality, vs_info = vs_info,
        efficacy = efficacy, neighbors = neighbors, max_level = 2, sample_pair = sample_pair,
        imputation_mode = "deterministic", sample_mode = "mean", bandwidth = 1,
        zero.na = TRUE, shift_mode = "full", hed_assumption = "redistribute",
        dd_assumption = "organised", vax_imm_type = vax_imm_type, rho = 0,
        per_imm_type = TRUE, quiet = TRUE, seed = 42))
    Output
      # A tibble: 72 x 7
         dist_code  year serotype type    immunity_level live_births sample
         <chr>     <int> <chr>    <chr>            <dbl>       <dbl> <chr> 
       1 D0         2015 Sero1    mucosal          0.531         400 mean  
       2 D0         2015 Sero1    humoral          0.809         400 mean  
       3 D1         2015 Sero1    mucosal          0.629         350 mean  
       4 D1         2015 Sero1    humoral          0.890         350 mean  
       5 D2         2015 Sero1    mucosal          0.386         300 mean  
       6 D2         2015 Sero1    humoral          0.775         300 mean  
       7 D0         2015 Sero2    mucosal          0.677         400 mean  
       8 D0         2015 Sero2    humoral          0.854         400 mean  
       9 D1         2015 Sero2    mucosal          0.771         350 mean  
      10 D1         2015 Sero2    humoral          0.924         350 mean  
      # i 62 more rows

---

    Code
      dplyr::tibble(compute_immunity_samples(n_samples = 2, ri_data = ri_data,
        live_births = live_births, birth_seasonality = birth_seasonality, vs_info = vs_info,
        efficacy = efficacy, neighbors = neighbors, max_level = 2, sample_pair = sample_pair,
        imputation_mode = "custom", sample_mode = function(r, na_idx, notnull_idx)
          mean(r[notnull_idx]), bandwidth = 1, zero.na = TRUE, shift_mode = "full",
        hed_assumption = "redistribute", dd_assumption = "organised", vax_imm_type = vax_imm_type,
        rho = 0, per_imm_type = TRUE, quiet = TRUE, seed = 42))
    Output
      # A tibble: 48 x 7
         dist_code  year serotype type    immunity_level live_births sample
         <chr>     <int> <chr>    <chr>            <dbl>       <dbl>  <int>
       1 D0         2015 Sero1    mucosal          0.531         400      1
       2 D0         2015 Sero1    humoral          0.809         400      1
       3 D1         2015 Sero1    mucosal          0.629         350      1
       4 D1         2015 Sero1    humoral          0.890         350      1
       5 D2         2015 Sero1    mucosal          0.386         300      1
       6 D2         2015 Sero1    humoral          0.775         300      1
       7 D0         2015 Sero2    mucosal          0.677         400      1
       8 D0         2015 Sero2    humoral          0.854         400      1
       9 D1         2015 Sero2    mucosal          0.771         350      1
      10 D1         2015 Sero2    humoral          0.924         350      1
      # i 38 more rows

---

    Code
      dplyr::tibble(summarize_immunity_samples(compute_immunity_samples(n_samples = 2,
        ri_data = ri_data, live_births = live_births, birth_seasonality = birth_seasonality,
        vs_info = vs_info, efficacy = efficacy, neighbors = neighbors, max_level = 2,
        sample_pair = sample_pair, imputation_mode = "stochastic", sample_mode = "gaussian",
        bandwidth = 1, zero.na = TRUE, shift_mode = "full", hed_assumption = "redistribute",
        dd_assumption = "organised", vax_imm_type = vax_imm_type, rho = 0,
        per_imm_type = TRUE, quiet = TRUE, seed = 42)))
    Output
      # A tibble: 24 x 12
         dist_code  year serotype type    .mean   .sd .median .lower .upper .ci95l
         <chr>     <int> <chr>    <chr>   <dbl> <dbl>   <dbl>  <dbl>  <dbl>  <dbl>
       1 D0         2015 Sero1    mucosal 0.531     0   0.531  0.531  0.531  0.531
       2 D0         2015 Sero1    humoral 0.809     0   0.809  0.809  0.809  0.809
       3 D1         2015 Sero1    mucosal 0.629     0   0.629  0.629  0.629  0.629
       4 D1         2015 Sero1    humoral 0.890     0   0.890  0.890  0.890  0.890
       5 D2         2015 Sero1    mucosal 0.386     0   0.386  0.386  0.386  0.386
       6 D2         2015 Sero1    humoral 0.775     0   0.775  0.775  0.775  0.775
       7 D0         2015 Sero2    mucosal 0.677     0   0.677  0.677  0.677  0.677
       8 D0         2015 Sero2    humoral 0.854     0   0.854  0.854  0.854  0.854
       9 D1         2015 Sero2    mucosal 0.771     0   0.771  0.771  0.771  0.771
      10 D1         2015 Sero2    humoral 0.924     0   0.924  0.924  0.924  0.924
      # i 14 more rows
      # i 2 more variables: .ci95u <dbl>, live_births <dbl>

