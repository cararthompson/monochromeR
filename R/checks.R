#' Checks colour variables are either RGB values, hex colour codes or a recognised colour name
#' and converts to rgb (helper funct)
#'
#' @param colour The colour string / rgb vector to check
#' @param colour_variable_name The name of the variable, for readability of error messages
#'
#' @return A named numeric vector, `c(r = , g = , b = )`. An error message if the
#' colour value can't be interpreted.
#'
#' Before monochromeR 0.3.0, colour names and hex codes returned a one-column
#' matrix. If you need that format, use `as.matrix()` on the result.
#' @export
#'
#' @examples check_colour_return_rgb("White", "test_colour")
#' \dontrun{
#' check_colour_return_rgb("foo", "test_colour")
#' }
#'
check_colour_return_rgb <- function(colour, colour_variable_name) {
  lifecycle::deprecate_soft(
    when = "0.3.0",
    what = I("Returning a matrix from `check_colour_return_rgb()`"),
    details = paste(
      "It now returns a named vector, `c(r = , g = , b = )`.",
      "Use `as.matrix()` on the result if you need a one-column matrix."
    )
  )
  colour_to_rgb(colour, colour_variable_name)
}

# Internal version of check_colour_return_rgb(), used throughout the package so
# that internal calls don't trigger the deprecation warning above.
# `call` is the user-facing function to name in error messages.
colour_to_rgb <- function(colour, colour_variable_name,
                          call = rlang::caller_env()) {
  if (is.character(colour) && length(colour) == 1) {
    # Catch any col2rgb() error, whatever language/spelling R reports it in
    col_rgb <- tryCatch(grDevices::col2rgb(colour), error = function(e) NULL)
    if (is.null(col_rgb)) {
      mr_abort(
        c(
          paste(
            "The string you provided for {.arg {colour_variable_name}} is",
            "neither a hex colour code (e.g. \"#ffffff\") nor a recognised",
            "colour name (e.g. \"white\")."
          ),
          "x" = "You supplied {.val {colour}}."
        ),
        class = "colour_name",
        call = call
      )
    }
  } else if (is.vector(colour) && is.numeric(colour) && length(colour) == 3) {
    if (anyNA(colour) || any(colour < 0 | colour > 255)) {
      supplied <- paste(colour, collapse = ", ")
      mr_abort(
        c(
          paste(
            "The values you provided for {.arg {colour_variable_name}}",
            "({supplied}) are not all between 0 and 255."
          ),
          "i" = paste(
            "RGB values must be between 0 and 255",
            "(e.g. {.code c(15, 75, 99)})."
          )
        ),
        class = "rgb_range",
        call = call
      )
    }
    col_rgb <- colour
  } else {
    mr_abort(
      paste(
        "{.arg {colour_variable_name}} must either be a recognised colour",
        "name (e.g. \"white\"), a hex colour code (e.g. \"#ffffff\") or",
        "vector of length 3 (red value, green value, blue value), with all",
        "values between 0 and 255."
      ),
      class = "colour_type",
      call = call
    )
  }
  c(
    r = as.numeric(col_rgb[1]),
    g = as.numeric(col_rgb[2]),
    b = as.numeric(col_rgb[3])
  )
}
