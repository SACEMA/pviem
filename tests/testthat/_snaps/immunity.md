# distribute_doses works

    Code
      distribute_doses(c(4000, 9000, 5000, 7000), pop_size = 10000, dd_assumption = "random")
    Output
      [1] 1143 3702 3885 1197

# immunity estimation (by vaccine or immunity type) works

    Code
      dplyr::tibble(compute_immunity(ri_data, efficacy, dd_assumption = "organised")[
        order(dist_code, year, vaccine, serotype), ])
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
      dplyr::tibble(compute_immunity(ri_data, efficacy, dd_assumption = "random")[
        order(dist_code, year, vaccine, serotype), ])
    Output
      # A tibble: 24 x 7
         dist_code  year serotype vaccine immunity_level zero_dose live_births
         <chr>     <int> <chr>    <chr>            <dbl>     <dbl>       <dbl>
       1 D0         2015 Sero1    VaxA             0.539   0               400
       2 D0         2015 Sero2    VaxA             0.706   0               400
       3 D0         2015 Sero1    VaxB             0.674   0.105           400
       4 D0         2015 Sero2    VaxB             0.755   0.00250         400
       5 D0         2016 Sero1    VaxA             0.329   0.4             450
       6 D0         2016 Sero2    VaxA             0.337   0.378           450
       7 D0         2016 Sero1    VaxB             0.717   0.0622          450
       8 D0         2016 Sero2    VaxB             0.768   0.0133          450
       9 D1         2015 Sero1    VaxA             0.577   0.0429          350
      10 D1         2015 Sero2    VaxA             0.713   0.0457          350
      # i 14 more rows

---

    Code
      dplyr::tibble(compute_immunity_by_type(compute_immunity(ri_data, efficacy,
        dd_assumption = "organised"), vax_imm_type = list(VaxA = c("mucosal",
        "humoral"), VaxB = "humoral"))[order(dist_code, year, serotype), ])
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
      dplyr::tibble(compute_immunity_by_type(compute_immunity(ri_data, efficacy,
        dd_assumption = "random"), vax_imm_type = list(VaxA = c("mucosal", "humoral"),
      VaxB = "humoral"))[order(dist_code, year, serotype), ])
    Output
      # A tibble: 24 x 6
         dist_code  year serotype type    immunity_level live_births
         <chr>     <int> <chr>    <chr>            <dbl>       <dbl>
       1 D0         2015 Sero1    mucosal          0.549         400
       2 D0         2015 Sero1    humoral          0.742         400
       3 D0         2015 Sero2    mucosal          0.687         400
       4 D0         2015 Sero2    humoral          0.824         400
       5 D0         2016 Sero1    mucosal          0.319         450
       6 D0         2016 Sero1    humoral          0.714         450
       7 D0         2016 Sero2    mucosal          0.332         450
       8 D0         2016 Sero2    humoral          0.765         450
       9 D1         2015 Sero1    mucosal          0.583         350
      10 D1         2015 Sero1    humoral          0.794         350
      # i 14 more rows

---

    Code
      waldo::compare(compute_immunity(ri_data, efficacy, dd_assumption = "organised")[,
        c("dist_code", "year", "serotype", "immunity_level")],
      compute_immunity_by_type(compute_immunity(ri_data, efficacy, dd_assumption = "organised"),
      vax_imm_type = list(VaxA = "mucosal", VaxB = "humoral"))[, c("dist_code",
        "year", "serotype", "immunity_level")])
    Output
      v No differences

