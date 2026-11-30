#' Check a colour and convert it to RGB values
#'
#' @description
#' `r lifecycle::badge("deprecated")`
#'
#' `check_colour_return_rgb()` is deprecated as of monochromeR 0.3.0 and will
#' be removed in a future version. It was designed for use inside the package.
#' To get the red, green and blue values of a colour, use
#' [grDevices::col2rgb()] instead.
#'
#' @param colour A recognised colour name (e.g. "white"), a hex colour code
#' (e.g. "#ffffff") or a vector of length 3 (red value, green value, blue
#' value), with all values between 0 and 255.
#' @param colour_variable_name The name of the variable, for readability of
#' error messages.
#'
#' @return A named numeric vector, `c(r = , g = , b = )`. An error if the
#' colour can't be interpreted.
#'
#' Before monochromeR 0.3.0, colour names and hex codes returned a one-column
#' matrix. If you need that format, use `as.matrix()` on the result.
#' @keywords internal
#' @export
#'
#' @examples
#' # Instead of check_colour_return_rgb("white", "my_colour"):
#' grDevices::col2rgb("white")
check_colour_return_rgb <- function(colour, colour_variable_name) {
  lifecycle::deprecate_warn(
    when = "0.3.0",
    what = "check_colour_return_rgb()",
    with = I("`grDevices::col2rgb()`"),
    details = paste(
      "It also now returns a named vector, `c(r = , g = , b = )`, rather",
      "than a matrix."
    )
  )
  colour_to_rgb(colour, colour_variable_name)
}

# Internal version of check_colour_return_rgb(), used throughout the package so
# that internal calls don't trigger the deprecation warning above.
# `call` is the user-facing function to name in error messages.
colour_to_rgb <- function(
  colour,
  colour_variable_name,
  call = rlang::caller_env()
) {
  if (is.character(colour) && length(colour) == 1) {
    if (!is_colour_string(colour)) {
      monochromeR_stop(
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
    col_rgb <- grDevices::col2rgb(colour)
  } else if (is.vector(colour) && is.numeric(colour) && length(colour) == 3) {
    if (anyNA(colour) || any(colour < 0 | colour > 255)) {
      supplied <- paste(colour, collapse = ", ")
      monochromeR_stop(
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
    monochromeR_stop(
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

# TRUE for a single hex code or recognised colour name. NA is rejected:
# col2rgb() would otherwise read it as transparent white.
is_colour_string <- function(x) {
  if (!is.character(x) || length(x) != 1 || is.na(x)) {
    return(FALSE)
  }
  # Catch any col2rgb() error, whatever language/spelling R reports it in
  !is.null(tryCatch(grDevices::col2rgb(x), error = function(e) NULL))
}

# TRUE for anything colour_to_rgb() would try to read as a colour. Numeric
# vectors of length 3 count, even if out of range, so that they get the
# range error rather than a less specific one.
looks_like_colour <- function(x) {
  is_colour_string(x) || (is.vector(x) && is.numeric(x) && length(x) == 3)
}

check_n_colours <- function(n_colours, call = rlang::caller_env()) {
  is_count <- is.numeric(n_colours) &&
    length(n_colours) == 1 &&
    !is.na(n_colours) &&
    is.finite(n_colours) &&
    n_colours >= 1 &&
    n_colours == round(n_colours)

  if (!is_count) {
    monochromeR_stop(
      c(
        "{.arg n_colours} must be a whole number of 1 or more (e.g. 5).",
        "x" = supplied_description(n_colours)
      ),
      class = "n_colours",
      call = call
    )
  }
  invisible()
}

check_flag <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!rlang::is_bool(x)) {
    monochromeR_stop(
      c(
        "{.arg {arg}} must be either TRUE or FALSE.",
        "x" = supplied_description(x)
      ),
      class = "not_flag",
      call = call
    )
  }
  invisible()
}

# "You supplied 2.5." for single values, "You supplied a character vector."
# for anything else
supplied_description <- function(x) {
  if (is.atomic(x) && length(x) == 1) {
    cli_escape(cli::format_inline("You supplied {.val {x}}."))
  } else {
    cli_escape(cli::format_inline("You supplied {.obj_type_friendly {x}}."))
  }
}
