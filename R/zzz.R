.datatable.aware <- TRUE

.onLoad <- function(libname, pkgname) {
  S7::S7_on_load()
  utils::globalVariables(
    c(
      c(".", "year", "age", "dist_code", "dose", "dose_num", "doses", "n_doses", "live_births", "vaccine"),
      c("vaccine_type", "distributed_doses", "efficacy", "immunity_level", "prop", "age_group", "shift_prop"),
      c("serotype", "digits", "from", "to", "n", "month", 'births', 'birth_prop', 'age_unit', 'type', ".mean", ".sd"),
      c(".median", "upper", ".se", "lower", ".ci95l", ".ci95u", "ok", "len", "first_idx")
    )
  )
  # Set default column mappings
  config_pviem()

  invisible()
}
.onUnload <- function(...) {
  S7::S7_on_unload()
}
# This meant to be at the top level after the previous
S7::S7_on_build()

.onAttach <- function(libname, pkgname) {
  # Optional startup message
  packageStartupMessage("pviem loaded. Use config_pviem() to configure global settings.")
}
