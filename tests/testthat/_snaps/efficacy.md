# Efficacy preprocessing works

    Code
      efficacy
    Output
        vaccine_type serotype     type dose_num efficacy from   to
      1   VaxA-type1    Sero1  n-doses        0      0.5   NA 2015
      2   VaxA-type1    Sero1  n doses        1      0.8   NA 2015
      3   VaxA-type1    Sero2 per_dose        0      0.6   NA 2015
      4   VaxA-type2   Sero12 per-dose        0      0.5 2016   NA
      5   VaxB-type1   Sero21  n doses        1      0.6 2010   NA
      6   VaxB-type1   Sero21   ndoses        2      0.9 2010   NA

---

    Code
      vs_info
    Output
        vaccine dose_num age age_unit
      1    VaxA        0   0     week
      2    VaxA        1   6    month
      3    VaxB        1  10     week
      4    VaxB        2  18    month

---

    Code
      preprocess_efficacy(efficacy, vs_info) %>% dplyr::arrange(vaccine, vaccine_type,
        serotype, dose)
    Output
      # A tibble: 12 x 7
         vaccine vaccine_type serotype dose  efficacy  from    to
         <chr>   <chr>        <chr>    <chr>    <dbl> <dbl> <dbl>
       1 VaxA    VaxA-type1   Sero1    VaxA0     0.5     NA  2015
       2 VaxA    VaxA-type1   Sero1    VaxA1     0.8     NA  2015
       3 VaxA    VaxA-type1   Sero2    VaxA0     0.6     NA  2015
       4 VaxA    VaxA-type1   Sero2    VaxA1     0.84    NA  2015
       5 VaxA    VaxA-type2   Sero1    VaxA0     0.5   2016    NA
       6 VaxA    VaxA-type2   Sero1    VaxA1     0.75  2016    NA
       7 VaxA    VaxA-type2   Sero2    VaxA0     0.5   2016    NA
       8 VaxA    VaxA-type2   Sero2    VaxA1     0.75  2016    NA
       9 VaxB    VaxB-type1   Sero1    VaxB1     0.6   2010    NA
      10 VaxB    VaxB-type1   Sero1    VaxB2     0.9   2010    NA
      11 VaxB    VaxB-type1   Sero2    VaxB1     0.6   2010    NA
      12 VaxB    VaxB-type1   Sero2    VaxB2     0.9   2010    NA

