#' @keywords keyword internal
#' Validate input data frames for required columns and types
validate_data <- function(df, req_cols, df_name) {
  abort_missing_cols(df, names(req_cols), df_name = df_name)
  abort_bad_col_type(df, req_cols, df_name = df_name)
}

#' @keywords internal
#' Validate vaccination schedule information data frame
validate_vs_info <- function(vs_info, preprocessed = FALSE) {
  df_name <- "vs_info"
  req_cols <- if (preprocessed) {
    list(
      vaccine  = c('character', 'factor'),
      dose     = c('character', 'factor'),
      age      = c('numeric', 'integer')
    )
  } else {
    list(
      vaccine  = c('character', 'factor'),
      dose_num = c('numeric', 'integer'),
      age      = c('numeric', 'integer'),
      age_unit = c('character', 'factor')
    )
  }

  validate_data(vs_info, req_cols, df_name = df_name)
  abort_duplicated_rows(vs_info, df_name = df_name)
  if (!preprocessed)
    abort_bad_set(vs_info$age_unit |> tolower(), c("week", "month", "year"), arg_name = "age_unit")
}

#' @keywords internal
#' Validate vaccination schedule information data frame
validate_efficacy <- function(efficacy, preprocessed = FALSE) {
  df_name <- "efficacy"
  req_cols <- if (!preprocessed) {
    list(
      type     = c('character', 'factor'),
      vaccine_type  = c('character', 'factor'),
      serotype = c('character', 'factor'),
      dose_num = c('numeric', 'integer'),
      efficacy = c('numeric', 'integer'),
      from     = c('numeric', 'integer'),
      to       = c('numeric', 'integer')
    )
  } else {
    list(
      vaccine  = c('character', 'factor'),
      vaccine_type  = c('character', 'factor'),
      serotype = c('character', 'factor'),
      dose     = c('character', 'factor'),
      efficacy = c('numeric', 'integer'),
      from     = c('numeric', 'integer'),
      to       = c('numeric', 'integer')
    )
  }

  validate_data(efficacy, req_cols, df_name = df_name)
  abort_duplicated_rows(efficacy, df_name = df_name)
  if (!preprocessed) {
    # patt <- paste0("^", patterns$dose_type, "$", collapse = "|")
    patt <- paste0(patterns$dose_type, collapse = "|")
    must = paste('be either "per-dose" or "n-doses"; any non alphanumeric separator (e.g "-", "_", " ")',
                 'between "per" and "dose" or "n" and "doses" is allowed')
    abort_mismatch(efficacy$type, patt, must, arg_name = "type", df_name = df_name, ignore.case = TRUE)
  }
}
