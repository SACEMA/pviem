# distribute_doses works

    Code
      distribute_doses(c(4000, 9000, 5000, 7000), pop_size = 10000, dd_assumption = "random")
    Output
      [1] 1143 3702 3885 1197

# immunity estimation (by vaccine or immunity type) works

    Code
      compute_immunity(ri_data, efficacy, dd_assumption = "organised")
    Output
      # A tibble: 24 x 7
         dist_code  year serotype vaccine immunity_level zero_dose live_births
         <chr>     <int> <chr>    <chr>            <dbl>     <dbl>       <dbl>
       1 D0         2015 Sero1    VaxA             0.544     0             400
       2 D0         2015 Sero2    VaxA             0.69      0             400
       3 D0         2015 Sero1    VaxB             0.638     0.25          400
       4 D0         2015 Sero2    VaxB             0.575     0.25          400
       5 D0         2016 Sero1    VaxA             0.278     0.556         450
       6 D0         2016 Sero2    VaxA             0.278     0.556         450
       7 D0         2016 Sero1    VaxB             0.667     0.222         450
       8 D0         2016 Sero2    VaxB             0.6       0.222         450
       9 D1         2015 Sero1    VaxA             0.564     0.143         350
      10 D1         2015 Sero2    VaxA             0.686     0.143         350
      # i 14 more rows

---

    Code
      compute_immunity(ri_data, efficacy, dd_assumption = "random")
    Output
      # A tibble: 24 x 7
         dist_code  year serotype vaccine immunity_level zero_dose live_births
         <chr>     <int> <chr>    <chr>            <dbl>     <dbl>       <dbl>
       1 D0         2015 Sero1    VaxA             0.532   0               400
       2 D0         2015 Sero2    VaxA             0.686   0               400
       3 D0         2015 Sero1    VaxB             0.674   0.107           400
       4 D0         2015 Sero2    VaxB             0.760   0.0175          400
       5 D0         2016 Sero1    VaxA             0.292   0.451           450
       6 D0         2016 Sero2    VaxA             0.304   0.442           450
       7 D0         2016 Sero1    VaxB             0.709   0.0667          450
       8 D0         2016 Sero2    VaxB             0.766   0.00444         450
       9 D1         2015 Sero1    VaxA             0.57    0.0429          350
      10 D1         2015 Sero2    VaxA             0.723   0.0371          350
      # i 14 more rows

---

    Code
      compute_immunity_by_type(compute_immunity(ri_data, efficacy, dd_assumption = "organised"),
      vax_imm_type = list(VaxA = c("mucosal", "humoral"), VaxB = "humoral"))
    Output
      # A tibble: 24 x 6
         dist_code  year serotype type    immunity_level live_births
         <chr>     <int> <chr>    <chr>            <dbl>       <dbl>
       1 D0         2015 Sero1    mucosal          0.544         400
       2 D0         2015 Sero1    humoral          0.715         400
       3 D0         2015 Sero2    mucosal          0.69          400
       4 D0         2015 Sero2    humoral          0.754         400
       5 D0         2016 Sero1    mucosal          0.278         450
       6 D0         2016 Sero1    humoral          0.667         450
       7 D0         2016 Sero2    mucosal          0.278         450
       8 D0         2016 Sero2    humoral          0.601         450
       9 D1         2015 Sero1    mucosal          0.564         350
      10 D1         2015 Sero1    humoral          0.796         350
      # i 14 more rows

---

    Code
      compute_immunity_by_type(compute_immunity(ri_data, efficacy, dd_assumption = "random"),
      vax_imm_type = list(VaxA = c("mucosal", "humoral"), VaxB = "humoral"))
    Output
      # A tibble: 24 x 6
         dist_code  year serotype type    immunity_level live_births
         <chr>     <int> <chr>    <chr>            <dbl>       <dbl>
       1 D0         2015 Sero1    mucosal          0.541         400
       2 D0         2015 Sero1    humoral          0.738         400
       3 D0         2015 Sero2    mucosal          0.679         400
       4 D0         2015 Sero2    humoral          0.823         400
       5 D0         2016 Sero1    mucosal          0.321         450
       6 D0         2016 Sero1    humoral          0.709         450
       7 D0         2016 Sero2    mucosal          0.314         450
       8 D0         2016 Sero2    humoral          0.779         450
       9 D1         2015 Sero1    mucosal          0.588         350
      10 D1         2015 Sero1    humoral          0.801         350
      # i 14 more rows

---

    Code
      waldo::compare(compute_immunity(ri_data, efficacy, dd_assumption = "organised") %>%
        select(c("dist_code", "year", "serotype", "immunity_level")),
      compute_immunity_by_type(compute_immunity(ri_data, efficacy, dd_assumption = "organised"),
      vax_imm_type = list(VaxA = "mucosal", VaxB = "humoral")) %>% select(c(
        "dist_code", "year", "serotype", "immunity_level")))
    Output
      v No differences

