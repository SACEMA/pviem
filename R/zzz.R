.onLoad <- function(libname, pkgname) {
  utils::globalVariables(
    c(".", "year", "age", "dist_code", "dose", "dose_num", "doses", "n_doses", "live_births",
      "vaccine", "vaccine_type", "distributed_doses", "efficacy", "immune", "immune_prop", "immunity_level",
      "shift_prop", "pop_size", "age_group", "serotype", "digits", "from", "to", "n",
      "year_portion", "n_months", "remainder", "month", 'births', 'birth_prop', 'age_unit', 'type',
      ".mean", ".sd", ".median", "lower", "upper", ".se", ".ci95l", ".ci95u")
  )
}
