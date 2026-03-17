.onLoad <- function(libname, pkgname) {
  utils::globalVariables(
    c(
      c(".", "year", "age", "dist_code", "dose", "dose_num", "doses", "n_doses", "live_births", "vaccine"),
      c("vaccine_type", "distributed_doses", "efficacy", "immunity_level", "prop", "age_group", "shift_prop"),
      c("serotype", "digits", "from", "to", "n", "month", 'births', 'birth_prop', 'age_unit', 'type', ".mean", ".sd"),
      c(".median", "upper", ".se", "lower", ".ci95l", ".ci95u", "ok", "len", "first_idx")
    )
  )

  # Initialize configuration
  pviem_env$column_map <- pviem_env$DEFAULT_COLUMN_MAP
  # Lock the environment to prevent accidental modifications to configuration variables
  lockEnvironment(pviem_env, bindings = TRUE)

  # Optional startup message
  packageStartupMessage("pviem loaded. Use setup_pviem() to configure column mappings.")

  invisible()
}
