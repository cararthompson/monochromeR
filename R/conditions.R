# Classed conditions ----------------------------------------------------------
#
# Every error, warning and message from the package goes through one of these
# helpers, so each condition has a specific class (e.g.
# "monochromeR_error_colour_name") plus a package-wide class
# ("monochromeR_error"). Users and tests can then catch conditions by class
# rather than by matching message text.
#
# `message` is a cli-formatted character vector: unnamed for the headline,
# "i" for hints and "x" for what went wrong. It's interpolated in the caller's
# environment.

mr_abort <- function(message, class, call = rlang::caller_env(),
                     .envir = parent.frame()) {
  cli::cli_abort(
    message,
    class = c(paste0("monochromeR_error_", class), "monochromeR_error"),
    call = call,
    .envir = .envir
  )
}

mr_warn <- function(message, class, .envir = parent.frame()) {
  cli::cli_warn(
    message,
    class = c(paste0("monochromeR_warning_", class), "monochromeR_warning"),
    .envir = .envir
  )
}

mr_inform <- function(message, class, .envir = parent.frame()) {
  cli::cli_inform(
    message,
    class = c(paste0("monochromeR_message_", class), "monochromeR_message"),
    .envir = .envir
  )
}
