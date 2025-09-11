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
      age      = 'numeric'
    )
  } else {
    list(
      vaccine  = c('character', 'factor'),
      dose_num = 'numeric',
      age      = 'numeric',
      age_unit = c('character', 'factor')
    )
  }

  validate_data(vs_info, req_cols, df_name = df_name)
  abort_duplicated_rows(vs_info, df_name = df_name)
  abort_bad_set(vs_info$age_unit |> tolower(), c("week", "month", "year"), arg_name = "age_unit")
}
