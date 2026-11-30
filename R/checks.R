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
colour_to_rgb <- function(colour, colour_variable_name) {
  if (is.character(colour) & length(colour) == 1) {
    # Catch any col2rgb() error, whatever language/spelling R reports it in
    col_rgb <- tryCatch(grDevices::col2rgb(colour), error = function(e) NULL)
    if (is.null(col_rgb)) {
      stop(paste0("
\nThe string you provided for ", colour_variable_name, " is neither a hex colour code (e.g. \"#ffffff\")
nor a recognised colour name (e.g. \"white\")."))
    }
  } else if (is.vector(colour) &
    is.numeric(colour) &
    length(colour) == 3) {
    if (any(is.na(colour)) || any(colour < 0 | colour > 255)) {
      stop(paste0("
\nThe values you provided for ", colour_variable_name, " (", paste(colour, collapse = ", "), ")
are not all between 0 and 255. RGB values must be between 0 and 255 (e.g. c(15, 75, 99))."))
    }
    col_rgb <- colour
  } else {
    stop(paste0("
\n", colour_variable_name, " must either be a recognised colour name (e.g. \"white\"),
a hex colour code (e.g. \"#ffffff\") or vector of length 3 (red value,
green value, blue value), with all values between 0 and 255."))
  }
  c(
    r = as.numeric(col_rgb[1]),
    g = as.numeric(col_rgb[2]),
    b = as.numeric(col_rgb[3])
  )
}
