#' Abort with a bad argument error
#' @keywords internal
abort_bad_arg <- function(arg, must, not = NULL) {
  msg <- sprintf("%s must %s", arg, must)
  if (!is.null(not)) {
    not <- typeof(not)
    msg <- sprintf("%s; not %s.", msg, not)
  }

  rlang::abort("error_bad_arg",
        message = msg,
        arg = arg,
        must = must,
        not = not
  )
}
