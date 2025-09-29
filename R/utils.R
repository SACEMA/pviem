#' Some patterns
#' @keywords internal
patterns <- list(
  dose_num = "\\d",
  dose_id = "^\\w+\\d$",
  dose_type = list(per_dose = "per[\\s\\W_]*dose", n_doses = "n[\\s\\W_]*doses")
)

#' Some type checking functions
#' @keywords internal
checkers <- list(
  numeric = checkmate::test_numeric,
  integer = checkmate::test_integer,
  character = checkmate::test_character
)
# get_patterns <- \(pattern, start = TRUE, end = TRUE) {
#   patterns |> vapply(\(x) paste0(if (start) "^", x, if (end) "$"), character(1))
# }

#' Check weither `x` is between `from` and `to`
#'
#' @param x A numeric vector
#' @param from Interval lower bound
#' @param to Interval upper bound
#'
#' @return Logical vector; TRUE where the `x` is between `from` and `to` and FALSE otherwise.
#'
#' @note
#' `NA` in `from` and `to` means `-Inf` and and `Inf` respectively
#'
#' @keywords internal
#'
is_between <- function(x, from, to) {
  # from[is.na(from)] <- -Inf
  # to[is.na(to)] <- Inf
  # (x >= from) & (x <= to)
  ((x >= from) | is.na(from)) & ((x <= to) | is.na(to))
}

#' Check if a vector (of integer) contains consecutive values
#'
#' @param x A numeric vector
#'
#' @return Logical; TRUE if the values are consecutives, FALSE otherwise.
#'
#' @keywords internal
#'
is_consecutive <- function(x) {
  n <- length(x)
  if (n > 1) (max(x) - min(x) + 1) == n else TRUE
  # all(diff(sort(x)) == 1)
}

#' Validate dose names
#'
#' @inheritParams commonParams
#' @param stopif_invalid Logical; if TRUE (default), stops execution with an error if any dose id is invalid.
#'
#' @return Logical; TRUE if all dose ids are valid, FALSE otherwise.
#'
#' @keywords internal
#'
validate_doses <- function(dose_names, stopif_invalid = TRUE) {
  is_valid <- grepl(patterns$dose_id, dose_names) |> all()
  if (!is_valid & stopif_invalid) {
    stop("Invalid dose id. Dose id should be in the format <vaccine><dose number>.")
  }
  is_valid
}

#' Get vaccines from doses names
#'
#' @inheritParams validate_doses
#' @param with_doses Logical; if TRUE, returns a named list where each name is a vaccine and the corresponding value
#' is a vector of dose ids for that vaccine. If FALSE (default), returns a vector of unique vaccine names.
#'
#' @return A vector of unique vaccine names or a named list of dose ids for each vaccine.
#'
#' @keywords internal
#'
get_vaccines <- function(dose_names, with_doses = FALSE) {
  validate_doses(dose_names)
  vaccines <- sub(
    paste0("(.*)", patterns$dose_num, "$"),
    "\\1",
    dose_names,
    perl = TRUE
  ) |>
    unique()
  if (with_doses) {
    sapply(vaccines, \(v) dose_names[grep(v, dose_names, perl = TRUE)], simplify = FALSE)
  } else {
    vaccines
  }
}

#' Get the pairing for redistribution
#'
#' @inheritParams commonParams
#' @inheritParams validate_doses
#'
#' @return A named list where each name is a focus dose and the corresponding value is the reference dose that
#' should not be exceeded when dealing with extra doses. The reference dose may represent live births or a prior dose.
#'
#' @keywords internal
#'
get_hed_pairs <- function(dose_names, hed_pair_ref = c("birth", "previous")) {
  hed_pair_ref <- match.arg(hed_pair_ref)
  if (hed_pair_ref == "birth") {
    validate_doses(dose_names)
    rd_pair <- rep("live_births", length(dose_names)) |>
      as.list() |>
      stats::setNames(dose_names)
  } else {
    vaccines <- get_vaccines(dose_names, with_doses = TRUE)
    rd_pair <- vaccines |>
      unname() |>
      lapply(\(vax) {
        tmp <- vax[order(vax, decreasing = TRUE)]
        c(utils::tail(tmp, -1), "live_births") |>
          as.list() |>
          stats::setNames(tmp)
      }) %>%
      unlist(recursive = FALSE)
  }
}

#' Get the default sample pair for bootstrapping
#'
#' Get the default sample pair for bootstrapping doses.
#'
#' @inheritParams commonParams
#'
#' @return A named list where each name is a dose id and the corresponding value is "live_births".
#'
#' @export
#'
get_default_sample_pair <- function(dose_names = NULL, ri_data = NULL) {
  if (is.null(dose_names) & is.null(ri_data)) {
    abort_bad_arg(
      arg = "Either 'dose_names' or 'ri_data'",
      must = 'be provided'
    )
  }
  if (is.null(dose_names)) {
    non_dose_cols = c("dist_code", "year", "live_births")
    rlang::warn(
      paste(
        "It is important to know that when 'sample_pair'/'dose_names isn't provided, doses data column names",
        "will be used to retrieve the dose names of the different vaccine to get the default sample pair",
        "(see documentation about sample_pair for more details). So make sure that in your doses",
        "data you only have dose columns (i.e OPV0, IPV1) and all/any subset of the following columns:",
        paste(non_dose_cols, collapse = ', ')
      ),
      'warn_sample_pair'
    )
    dose_names <- names(ri_data) |> setdiff(non_dose_cols)
  }
  rep("live_births", length(dose_names)) |>
    as.list() |>
    stats::setNames(dose_names)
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
  if (ext == ".rda" & (!is.character(name) | !nchar(name))) {
    stop("Please provide a name for the .rda file.")
  }
  if (!(is.list(data_vars) & is.null(names(data_vars))) | is.data.frame(data_vars)) {
    stop("data_vars must be a named list.")
  }

  get_path <- \(name) paste0(out_folder, name, ext)
  invisible(
    if (ext == ".rds") {
      lapply(names(data_vars), \(name) {
        saveRDS(data_vars[[name]], file = get_path(name))
      })
    } else {
      save(list = names(data_vars), file = get_path(name), envir = data_vars)
    }
  )
}
