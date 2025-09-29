#' Validate all the data required by the package
#'
#' @inheritParams commonParams
#'
#' @export
#'
validate_all_data <- function(vs_info, efficacy, ri_data, live_births, birth_seasonality = NULL) {
  validate_vs_info(vs_info, preprocessed = TRUE)
  validate_efficacy(efficacy, preprocessed = TRUE)
  validate_ri_data(ri_data, vs_info)
  validate_live_births(live_births)
  if (!is.null(birth_seasonality)) validate_birth_seasonality(birth_seasonality)
}

#' Validate vaccination schedule information data frame
#'
#' @inheritParams commonParams
#' @inheritParams handlerParams
#'
#' @export
#'
validate_vs_info <- function(vs_info, preprocessed = FALSE) {
  df_name <- vs_info |> rlang::enexpr() |> rlang::as_label()
  prefix <- ''
  req_cols_type <- if (preprocessed) {
    # prefix <- 'preprocessed'
    list(
      vaccine = c('character', 'factor'),
      dose = c('character', 'factor'),
      age = c('numeric', 'integer')
    )
  } else {
    list(
      vaccine = c('character', 'factor'),
      dose_num = c('numeric', 'integer'),
      age = c('numeric', 'integer'),
      age_unit = c('character', 'factor')
    )
  }

  abort_bad_col_set(vs_info, names(req_cols_type), df_name = df_name, is = 'both')
  abort_bad_col_type(vs_info, req_cols_type, df_name = df_name)
  abort_duplicated_rows(vs_info, df_name = df_name)
  if (!preprocessed) {
    abort_bad_set(
      vs_info$age_unit |> tolower(),
      c("week", "month", "year"),
      arg_name = "age_unit",
      df_name = df_name
    )
  }
}

#' Validate vaccination schedule information data frame
#'
#' @inheritParams commonParams
#' @inheritParams handlerParams
#'
#' @export
#'
validate_efficacy <- function(efficacy, preprocessed = FALSE) {
  df_name <- efficacy |> rlang::enexpr() |> rlang::as_label()
  prefix <- ''
  req_cols_type <- if (preprocessed) {
    # prefix <- 'preprocessed'
    list(
      vaccine = c('character', 'factor'),
      vaccine_type = c('character', 'factor'),
      serotype = c('character', 'factor'),
      dose = c('character', 'factor'),
      efficacy = c('numeric', 'integer'),
      from = c('numeric', 'integer'),
      to = c('numeric', 'integer')
    )
  } else {
    list(
      type = c('character', 'factor'),
      vaccine_type = c('character', 'factor'),
      serotype = c('character', 'factor'),
      dose_num = c('numeric', 'integer'),
      efficacy = c('numeric', 'integer'),
      from = c('numeric', 'integer'),
      to = c('numeric', 'integer')
    )
  }

  abort_bad_col_set(efficacy, names(req_cols_type), df_name = df_name, is = 'both')
  abort_bad_col_type(efficacy, req_cols_type, df_name = df_name)
  abort_duplicated_rows(efficacy, df_name = df_name)
  if (!preprocessed) {
    # patt <- paste0("^", patterns$dose_type, "$", collapse = "|")
    patt <- paste0(patterns$dose_type, collapse = "|")
    must = paste(
      'be either "per-dose" or "n-doses"; any non alphanumeric separator (e.g "-", "_", " ")',
      'between "per" and "dose" or "n" and "doses" is allowed'
    )
    abort_mismatch(efficacy$type, patt, must, arg_name = "type", df_name = df_name, ignore.case = TRUE)
  }
}

#' Validate routine immunization data
#'
#' @inheritParams commonParams
#'
#' @export
#'
validate_ri_data <- function(ri_data, vs_info) {
  df_name <- ri_data |> rlang::enexpr() |> rlang::as_label()
  validate_vs_info(vs_info, preprocessed = TRUE)
  dose_cols <- names(ri_data) |> intersect(vs_info$dose)
  req_cols_type <- c(
    list(
      dist_code = c('character', 'factor'),
      year = c('numeric', 'integer')
    ),
    dose_cols |> sapply(\(col) c('numeric', 'integer'), simplify = FALSE)
  )

  abort_bad_col_set(ri_data, names(req_cols_type), df_name = df_name, is = 'both')
  abort_bad_col_type(ri_data, req_cols_type, df_name = df_name)
  abort_duplicated_rows(ri_data, df_name = df_name)
  abort_non_consecutive_years(ri_data, df_name = df_name)
}

#' Validate live births data
#'
#' @inheritParams commonParams
#'
#' @export
#'
validate_live_births <- function(live_births) {
  df_name <- live_births |> rlang::enexpr() |> rlang::as_label()
  req_cols_type <- list(
    dist_code = c('character', 'factor'),
    year = c('numeric', 'integer'),
    live_births = c('numeric', 'integer')
  )

  abort_bad_col_set(live_births, names(req_cols_type), df_name = df_name, is = 'both')
  abort_bad_col_type(live_births, req_cols_type, df_name = df_name)
  abort_duplicated_rows(live_births, df_name = df_name)
  abort_non_consecutive_years(live_births, df_name = df_name)
}

#' Validate birth seasonality data
#'
#' @inheritParams commonParams
#'
#' @export
#'
validate_birth_seasonality <- function(birth_seasonality) {
  df_name <- birth_seasonality |> rlang::enexpr() |> rlang::as_label()
  req_cols_type <- list(
    dist_code = c('character', 'factor'),
    month = c('numeric', 'integer'),
    births = c('numeric', 'integer')
  )

  abort_bad_col_set(birth_seasonality, names(req_cols_type), df_name = df_name, is = 'both')
  abort_bad_col_type(birth_seasonality, req_cols_type, df_name = df_name)
  abort_duplicated_rows(birth_seasonality, df_name = df_name)
  abort_out_of_range(unique(birth_seasonality$month), 1, 12, arg_name = 'month', df_name = df_name)

  dup_month <- birth_seasonality %>%
    dplyr::summarise(
      len = length(month),
      ok = dplyr::if_else(len == 12, all(sort(month) == 1:12), F),
      .by = 'dist_code'
    ) %>%
    dplyr::filter(!ok) %>%
    dplyr::pull(dist_code)
  n = length(dup_month)
  if (n > 0) {
    msg = ""
    sp <- c('', 'has')
    if (nrow(dup_month) > 1) {
      msg <- sprintf("%s' and '", paste(dup_month[-n], collapse = "', '"))
      sp <- c('s', 'have')
    }
    msg <- c(
      "Duplicated/missing month(s)",
      sprintf("District%s '%s%s', %s dupplicated and/or missing month(s) in %s data", sp[1], msg, dup_month[n], df_name)
    )
    abort_on_condition_fail(FALSE, msg)
  }
}

