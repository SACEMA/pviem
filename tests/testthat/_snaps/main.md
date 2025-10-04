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
      compute_immunity_sample(ri_data = ri_data, doses_ratio = doses_ratio,
        shift_prop = shift_prop, efficacy = efficacy, neighbors = neighbors,
        max_level = 2, sample_pair = sample_pair, imputation_mode = "stochastic",
        sample_mode = "gaussian", bandwidth = 1, zero.na = TRUE, shift_mode = "full",
        hed_assumption = "redistribute", dd_assumption = "organised", vax_imm_type = vax_imm_type,
        rho = 0, per_imm_type = FALSE, quiet = TRUE)
    Output
      # A tibble: 24 x 7
         dist_code  year serotype vaccine immunity_level zero_dose live_births
         <chr>     <int> <chr>    <chr>            <dbl>     <dbl>       <dbl>
       1 D0         2015 Sero1    VaxA             0.531      0            400
       2 D0         2015 Sero2    VaxA             0.677      0            400
       3 D0         2015 Sero1    VaxB             0.594      0.25         400
       4 D0         2015 Sero2    VaxB             0.546      0.25         400
       5 D1         2015 Sero1    VaxA             0.629      0            350
       6 D1         2015 Sero2    VaxA             0.771      0            350
       7 D1         2015 Sero1    VaxB             0.703      0            350
       8 D1         2015 Sero2    VaxB             0.669      0            350
       9 D2         2015 Sero1    VaxA             0.386      0.42         300
      10 D2         2015 Sero2    VaxA             0.468      0.42         300
      # i 14 more rows

---

    Code
      compute_immunity_samples(n_samples = 2, ri_data = ri_data, live_births = live_births,
        birth_seasonality = birth_seasonality, vs_info = vs_info, efficacy = efficacy,
        neighbors = neighbors, max_level = 2, sample_pair = sample_pair,
        imputation_mode = "stochastic", sample_mode = "position", bandwidth = 1,
        zero.na = TRUE, shift_mode = "full", hed_assumption = "redistribute",
        dd_assumption = "organised", vax_imm_type = vax_imm_type, rho = 0,
        per_imm_type = TRUE, quiet = TRUE, seed = 42)
    Output
      # A tibble: 48 x 7
         sample dist_code  year serotype type    immunity_level live_births
          <int> <chr>     <int> <chr>    <chr>            <dbl>       <dbl>
       1      1 D0         2015 Sero1    mucosal          0.531         400
       2      1 D0         2015 Sero1    humoral          0.809         400
       3      1 D0         2015 Sero2    mucosal          0.677         400
       4      1 D0         2015 Sero2    humoral          0.854         400
       5      1 D1         2015 Sero1    mucosal          0.629         350
       6      1 D1         2015 Sero1    humoral          0.890         350
       7      1 D1         2015 Sero2    mucosal          0.771         350
       8      1 D1         2015 Sero2    humoral          0.924         350
       9      1 D2         2015 Sero1    mucosal          0.386         300
      10      1 D2         2015 Sero1    humoral          0.775         300
      # i 38 more rows

---

    Code
      compute_immunity_samples(n_samples = 2, ri_data = ri_data, live_births = live_births,
        birth_seasonality = birth_seasonality, vs_info = vs_info, efficacy = efficacy,
        neighbors = neighbors, max_level = 2, sample_pair = sample_pair,
        imputation_mode = "deterministic", sample_mode = "mean", bandwidth = 1,
        zero.na = TRUE, shift_mode = "full", hed_assumption = "redistribute",
        dd_assumption = "organised", vax_imm_type = vax_imm_type, rho = 0,
        per_imm_type = TRUE, quiet = TRUE, seed = 42)
    Output
      # A tibble: 72 x 7
         sample dist_code  year serotype type    immunity_level live_births
         <chr>  <chr>     <int> <chr>    <chr>            <dbl>       <dbl>
       1 mean   D0         2015 Sero1    mucosal          0.531         400
       2 mean   D0         2015 Sero1    humoral          0.809         400
       3 mean   D0         2015 Sero2    mucosal          0.677         400
       4 mean   D0         2015 Sero2    humoral          0.854         400
       5 mean   D1         2015 Sero1    mucosal          0.629         350
       6 mean   D1         2015 Sero1    humoral          0.890         350
       7 mean   D1         2015 Sero2    mucosal          0.771         350
       8 mean   D1         2015 Sero2    humoral          0.924         350
       9 mean   D2         2015 Sero1    mucosal          0.386         300
      10 mean   D2         2015 Sero1    humoral          0.775         300
      # i 62 more rows

---

    Code
      compute_immunity_samples(n_samples = 2, ri_data = ri_data, live_births = live_births,
        birth_seasonality = birth_seasonality, vs_info = vs_info, efficacy = efficacy,
        neighbors = neighbors, max_level = 2, sample_pair = sample_pair,
        imputation_mode = "custom", sample_mode = function(r, na_idx, notnull_idx)
          mean(r[notnull_idx]), bandwidth = 1, zero.na = TRUE, shift_mode = "full",
        hed_assumption = "redistribute", dd_assumption = "organised", vax_imm_type = vax_imm_type,
        rho = 0, per_imm_type = TRUE, quiet = TRUE, seed = 42)
    Output
      # A tibble: 48 x 7
         sample dist_code  year serotype type    immunity_level live_births
          <int> <chr>     <int> <chr>    <chr>            <dbl>       <dbl>
       1      1 D0         2015 Sero1    mucosal          0.531         400
       2      1 D0         2015 Sero1    humoral          0.809         400
       3      1 D0         2015 Sero2    mucosal          0.677         400
       4      1 D0         2015 Sero2    humoral          0.854         400
       5      1 D1         2015 Sero1    mucosal          0.629         350
       6      1 D1         2015 Sero1    humoral          0.890         350
       7      1 D1         2015 Sero2    mucosal          0.771         350
       8      1 D1         2015 Sero2    humoral          0.924         350
       9      1 D2         2015 Sero1    mucosal          0.386         300
      10      1 D2         2015 Sero1    humoral          0.775         300
      # i 38 more rows

---

    Code
      summarize_immunity_samples(compute_immunity_samples(n_samples = 2, ri_data = ri_data,
        live_births = live_births, birth_seasonality = birth_seasonality, vs_info = vs_info,
        efficacy = efficacy, neighbors = neighbors, max_level = 2, sample_pair = sample_pair,
        imputation_mode = "stochastic", sample_mode = "gaussian", bandwidth = 1,
        zero.na = TRUE, shift_mode = "full", hed_assumption = "redistribute",
        dd_assumption = "organised", vax_imm_type = vax_imm_type, rho = 0,
        per_imm_type = TRUE, quiet = TRUE, seed = 42))
    Output
      # A tibble: 24 x 12
         dist_code  year serotype type   .mean   .sd .median lower upper .ci95l .ci95u
         <chr>     <int> <chr>    <chr>  <dbl> <dbl>   <dbl> <dbl> <dbl>  <dbl>  <dbl>
       1 D0         2015 Sero1    mucos~ 0.531     0   0.531 0.531 0.531  0.531  0.531
       2 D0         2015 Sero1    humor~ 0.809     0   0.809 0.809 0.809  0.809  0.809
       3 D0         2015 Sero2    mucos~ 0.677     0   0.677 0.677 0.677  0.677  0.677
       4 D0         2015 Sero2    humor~ 0.854     0   0.854 0.854 0.854  0.854  0.854
       5 D1         2015 Sero1    mucos~ 0.629     0   0.629 0.629 0.629  0.629  0.629
       6 D1         2015 Sero1    humor~ 0.890     0   0.890 0.890 0.890  0.890  0.890
       7 D1         2015 Sero2    mucos~ 0.771     0   0.771 0.771 0.771  0.771  0.771
       8 D1         2015 Sero2    humor~ 0.924     0   0.924 0.924 0.924  0.924  0.924
       9 D2         2015 Sero1    mucos~ 0.386     0   0.386 0.386 0.386  0.386  0.386
      10 D2         2015 Sero1    humor~ 0.775     0   0.775 0.775 0.775  0.775  0.775
      # i 14 more rows
      # i 1 more variable: live_births <dbl>

