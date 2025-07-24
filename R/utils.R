# Some patterns
patterns <- list(
  dose_num = "\\d",
  dose_id = "^\\w+\\d$",
  dose_type = list(per_dose = "per[\\s\\W_]*dose", n_doses = "n[\\s\\W_]*doses")
)
# get_patterns <- \(pattern, start = TRUE, end = TRUE) {
#   patterns |> vapply(\(x) paste0(if (start) "^", x, if (end) "$"), character(1))
# }

#' @keywords internal
#'
#' Validate dose id
#'
#' @param dose_ids A vector of dose ids.
#' @param stopif_invalid Logical; if TRUE (default), stops execution with an error if any dose id is invalid.
#'
#' @return Logical; TRUE if all dose ids are valid, FALSE otherwise.
#'
validate_doses <- function(dose_ids, stopif_invalid = TRUE) {
  is_valid <- grepl(patterns$dose_id, dose_ids) |> all()
  if (!is_valid & stopif_invalid) stop("Invalid dose id. Dose id should be in the format <vaccine><dose number>.")
  is_valid
}

#' @keywords internal
#'
#' Get vaccines from doses id
#'
#' @inheritParams validate_doses
#' @param with_doses Logical; if TRUE, returns a named list where each name is a vaccine and the corresponding value
#' is a vector of dose ids for that vaccine. If FALSE (default), returns a vector of unique vaccine names.
#'
#' @return A vector of unique vaccine names or a named list of dose ids for each vaccine.
#'
get_vaccines <- function(dose_ids, with_doses = FALSE) {
  validate_doses(dose_ids)
  vaccines <- sub(paste0("(.*)", patterns$dose_num, "$"), "\\1", dose_ids, perl = TRUE) |> unique()
  if (with_doses) sapply(vaccines, \(v) dose_ids[grep(v, dose_ids)], simplify = FALSE)
  else vaccines
}

#' @keywords internal
#'
#' Get the pairing for redistribution
#'
#' @inheritParams commonParams
#' @inheritParams validate_doses
#'
#' @return A named list where each name is a focus dose and the corresponding value is the reference dose that
#' should not be exceeded when dealing with extra doses. The reference dose may represent live births or a prior dose.
#'
get_hed_pairs <- function(dose_ids, hed_pair_ref = c("birth", "previous")) {
  hed_pair_ref <- match.arg(hed_pair_ref)
  if (hed_pair_ref == "birth") {
    validate_doses(dose_ids)
    rd_pair <- rep("live_births", length(dose_ids)) |> as.list() |> stats::setNames(dose_ids)
  } else {
    vaccines <- get_vaccines(dose_ids, with_doses = TRUE)
    rd_pair <- vaccines |> unname() |> lapply(\(vax) {
      tmp <- vax[order(vax, decreasing = TRUE)]
      c(utils::tail(tmp, -1), "live_births") |> as.list() |> stats::setNames(tmp)
    }) %>%
      unlist(recursive = FALSE)
  }
}

#' Get the default sample pair for bootstrapping
#'
#' Get the default sample pair for bootstrapping doses.
#'
#' @inheritParams validate_doses
#'
#' @return A named list where each name is a dose id and the corresponding value is "live_births".
#'
#' @export
#'
get_default_sample_pair <- function(dose_ids) {
  rep("live_births", length(dose_ids)) |> as.list() |> stats::setNames(dose_ids)
}

#' Save data to .rds or .rda files
#'
#' @param data_vars A named list of variables to save.
#' Might be a list of data frames for .rds files or a any other object for .rda files.
#' @param out_folder The folder where the files will be saved.
#' @param name The name of the file (without extension) for .rda files.
#' @param ext The file extension to use (either ".rds" or ".rda").
#'
#' @return NULL
#'
#' @export
#'
save_data <- function(data_vars, out_folder, name = NULL, ext = c(".rds", ".rda")) {
  ext <- match.arg(ext)
  if (ext == ".rda" & (!is.character(name) | !nchar(name)))
    stop("Please provide a name for the .rda file.")
  if (!(is.list(data_vars) & is.null(names(data_vars))) | is.data.frame(data_vars))
    stop("data_vars must be a named list.")

  get_path <- \(name) paste0(out_folder, name, ext)
  invisible(
    if (ext == ".rds")
      lapply(names(data_vars), \(name) saveRDS(data_vars[[name]], file = get_path(name)))
    else
      save(list = names(data_vars), file = get_path(name), envir = data_vars)
  )
}

#-------
#' @keywords internal
load_dummy_data <- function(name, prefix = '') {
  rda_path <- file.path("data", paste0(prefix, name, ".rda"))
  script_path <- file.path("data-raw", paste0(name, ".R"))

  if (!file.exists(rda_path)) {
    # message(sprintf("Generating missing data: %s", name))
    source(script_path)
  }
  # else {
  #   load(rda_path)
  # }
}
#-------
