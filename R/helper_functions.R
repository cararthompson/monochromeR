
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
#' \dontrun{check_colour_return_rgb("foo", "test_colour")}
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
  if(is.character(colour) & length(colour) == 1) {
    # Catch any col2rgb() error, whatever language/spelling R reports it in
    col_rgb <- tryCatch(grDevices::col2rgb(colour), error = function(e) NULL)
    if(is.null(col_rgb)) {
      stop(paste0("
\nThe string you provided for ", colour_variable_name, " is neither a hex colour code (e.g. \"#ffffff\")
nor a recognised colour name (e.g. \"white\")."))
    }
  } else if(is.vector(colour) &
            is.numeric(colour) &
            length(colour) == 3) {
    if(any(is.na(colour)) || any(colour < 0 | colour > 255)) {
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
  c(r = as.numeric(col_rgb[1]),
    g = as.numeric(col_rgb[2]),
    b = as.numeric(col_rgb[3]))
}


#' Converts RGBA to RGB (helper function)
#'
#' @param colour_rgba A vector of length 4: c(red value, green value, blue value, alpha).
#' All colour values must be between 0 and 255. Alpha must be between 0 and 1.
#' @param background_colour Defaults to white. Users can specify a different colour to get
#' the hex code for their original colour blended with a specified background colour.
#' `background_colour` must either be a recognised colour name (e.g. "white"),
#' a hex colour code (e.g. "#ffffff") or vector of length 3 (red value, green value, blue value),
#' with all values between 0 and 255. The default value is white ("#ffffff").
#' @param ... Allows for US spelling of color/colour.
#'
#' @return A matrix of red, green and blue values
#' @export
#'
#' @examples rgba_to_rgb(c(52, 46, 39, 0.8))
#'
#' rgba_to_rgb(c(52, 46, 39, 0.8), "blue")
#'
#' rgba_to_rgb(c(52, 46, 39, 0.8), "#032cfc")
#'
rgba_to_rgb <- function(colour_rgba, background_colour = "#ffffff", ...){

  # Allows for US spelling input
  check_dots <- list(...)

  if(missing(colour_rgba) & "color_rgba" %in% names(check_dots)) {
    colour_rgba <- check_dots$color_rgba
  }

  if("background_color" %in% names(check_dots)) {
    background_colour <- check_dots$background_color
  }

  # get alpha
  if(length(colour_rgba) != 4) {
    stop("
colour_rgba must be vector of length 4: c(red value, green value, blue value, alpha).
All colour values must be between 0 and 255.
Alpha must be between 0 and 1.")
  }

  alpha <- colour_rgba[4]

  bg_col_rgb <- colour_to_rgb(background_colour, "background_colour")

  # get new colour
  new_col <- matrix(c(
    (1 - alpha) * bg_col_rgb[1] + alpha * colour_rgba[1],
    (1 - alpha) * bg_col_rgb[2] + alpha * colour_rgba[2],
    (1 - alpha) * bg_col_rgb[3] + alpha * colour_rgba[3]),
    nrow = 3,
    ncol = 1,
    dimnames = list(c("red","green","blue"))
  )
  return(new_col)
}


#' Converts RGB values to hex colour code
#'
#' @param x A matrix of red, blue and green values
#'
#' @return A corresponding hex colour code
#' @export
#'
#' @examples temp_rgb_matrix <- rgba_to_rgb(c(52, 46, 39, 0.8))
#' rgb_to_hex(temp_rgb_matrix)
#'
rgb_to_hex <- function(x){
  grDevices::rgb(x[1], x[2], x[3], maxColorValue = 255)
}

#' Converts Hex codes values to RGB vectors
#'
#' @param x A hex colour code or recognised colour name, or a vector of them
#'
#' @return A character vector the same length as `x`, with one
#' "r = , g = , b = " string per colour. Names of `x` are kept.
#' @export
#'
#' @examples hex_to_rgb("purple")
#' hex_to_rgb("#fafafa")
#' hex_to_rgb(c("unripe" = "#89973d", "ripe" = "#e8b92f"))
#'
hex_to_rgb <- function(x){

  rgb_matrix <- grDevices::col2rgb(x, alpha = FALSE)

  rgb_strings <- paste0("r = ", rgb_matrix["red", ],
                        ", g = ", rgb_matrix["green", ],
                        ", b = ", rgb_matrix["blue", ])
  names(rgb_strings) <- names(x)

  rgb_strings
}


