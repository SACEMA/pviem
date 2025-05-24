#' @param known_doses A data frame containing known doses. It should contain the columns `dist_code`, `year`, and the doses.
#'  Doses should be in the format `<vaccine><dose number>`, where `<vaccine>` is either "OPV" or "IPV" and `<dose number>` is an
#'  integer indicating the dose number.
#' @param doses_ratio A data frame containing the ratios for bootstrapping. The columns are the same as in `known_doses` with the addition
#'  of `live_births` column. It is typically the output of [compute_boot_sample()].
#' @param vs_info A data frame containing the vaccination schedule information as the return value of [preprocess_vs()].
#' @param efficacy A data frame containing vaccine efficacy as the return value of [preprocess_efficacy()].
#' @param live_births A data frame containing the number of babies born in a given district in a given year. It should contain the columns
#'  `dist_code`, `year`, and `live_births`.
#' @param neighbors A list specifying neighbors of each district by level as the return value of [get_neighbors()].
#' @param sample_pair A named list where each name is a dose we would like to bootstrap and the corresponding value is the dose
#'  we would like to use as denominator to compute the ratio used for bootstrapping. The reference dose may represent live births
#'  or any other dose.
#' @param doses_pair A named list where each name is a focus dose and the corresponding value is the reference dose that
#'  should not be exceeded. The reference dose may represent live births or a prior dose.
#' @param sample_mode A character string indicating the sampling mode. Either:
#'  * "uniform" (default): Sample uniformly from all non-null ratios for each missing value.
#'  * "normal": Sample normally from the ratios. The closest non-null ratios to a missing value will have the highest
#'  probability of being sampled.
#' @param shift_mode A character string indicating the shift mode.
#'  - "full" (default): Shift doses using the full proportion. This means that if the proportion is 0.5, half of the doses
#'  in a given year will be shifted to the previous year. However, if the proportion is 1.25, quarter of the doses
#'  in a given year will be shifted to the year before the previous year.
#'  - "partial": Shift doses using the integer part of the proportion. This means that if the proportion is 0.5,
#'  nothing happens. In the other hand, if the proportion is 1.25, the number of doses in a given year will be
#'  moved to the previous year. So the difference with the "full" mode is that nothing/everything is shifted.
#'  - "random": This is used when the proportion is not the same for all years for a given dose mainly due to
#'  some randomness which might have been introduced in the ratio.
#' @param rd_pair_ref A character specifying the reference (dose and/or live births) to be used for redistribution.
#'  If "birth" (default), the reference is the live births for all doses. However, if "previous", the reference is the previous dose
#'  for each dose except for the first dose which does not have a previous dose. Its reference is the live births.
#' @param dd_assumption A string indicating how to handle vaccine extra-doses based on the specification in `dose_pair`.
#'  Options are:
#'  - "organised" (default): TO BE DETAILED
#'  - "random": TO BE DETAILED
#' @param rd_assumption A string indicating the method of redistribution. Options are:
#'  - "neighbor" (default): Extra doses are redistributed proportionally to neighboring districts.
#'  - "discard": Extra doses are discarded if they exceed the reference dose.
#'  - "scale": The number of live births is increased to match the number of available doses, assuming that the reported doses are accurate and
#'    live birth data may be underestimated.
#' @param max_level The maximum neighborhood level to consider when redistributing doses.
#' @param quiet Logical; if TRUE (default), suppresses warnings during the redistribution process.
#'
#' @name commonParams
NULL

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
#' @noRd
validate_doses <- function(doses_id, stopif_invalid = TRUE) {
  is_valid <- grepl(patterns$dose_id, doses_id) |> all()
  if (!is_valid & stopif_invalid) stop("Invalid dose id. Dose id should be in the format <vaccine><dose number>.")
  is_valid
}

#' @keywords internal
#'
#' Get vaccines from doses id
#' @noRd
get_vaccines <- function(doses_id, with_doses = FALSE) {
  validate_doses(doses_id)
  vaccines <- sub(paste0("(.*)", patterns$dose_num, "$"), "\\1", doses_id, perl = TRUE) |> unique()
  if (with_doses) sapply(vaccines, \(v) doses_id[grep(v, doses_id)], simplify = FALSE)
  else vaccines
}

#' @keywords internal
#'
#' Get the pairing for redistribution
#' @noRd
get_rd_pairs <- function(doses_id, rd_pair_ref = c("birth", "previous")) {
  rd_pair_ref <- match.arg(rd_pair_ref)
  if (rd_pair_ref == "birth") {
    validate_doses(doses_id)
    rd_pair <- rep("live_births", length(doses_id)) |> as.list() |> stats::setNames(doses_id)
  } else {
    vaccines <- get_vaccines(doses_id, with_doses = TRUE)
    rd_pair <- vaccines |> unname() |> lapply(\(vax) {
      tmp <- vax[order(vax, decreasing = TRUE)]
      c(utils::tail(tmp, -1), "live_births") |> as.list() |> stats::setNames(tmp)
    }) %>%
      unlist(recursive = FALSE)
  }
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
#-------
