#' @keywords keyword internal
#' Validate input data frames for required columns and types
validate_data <- function(df, req_cols, df_name) {
  abort_missing_cols(df, names(req_cols), df_name = df_name)
  abort_bad_col_type(df, req_cols, df_name = df_name)
}

#' @keywords internal
#' Validate vaccination schedule information data frame
validate_vs_info <- function(vs_info) {
  df_name <- "vs_info"
  req_cols <- list(
    vaccine  = c('character', 'factor'),
    dose_num = 'numeric',
    age      = 'numeric',
    age_unit = c('character', 'factor')
  )

  validate_data(vs_info, req_cols, df_name = df_name)
  abort_duplicated_rows(vs_info, df_name = df_name)
  abort_bad_set(vs_info$age_unit, c("week", "month", "year"), arg_name = "age_unit")
}
