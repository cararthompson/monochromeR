#' Converts RGBA to RGB (helper function)
#'
#' @param colour_rgba A vector of length 4: c(red value, green value, blue value, alpha).
#' All colour values must be between 0 and 255. Alpha must be between 0 and 1.
#' @param background_colour Defaults to white. Users can specify a different colour to get
#' the hex code for their original colour blended with a specified background colour.
#' `background_colour` must either be a recognised colour name (e.g. "white"),
#' a hex colour code (e.g. "#ffffff") or vector of length 3 (red value, green value, blue value),
#' with all values between 0 and 255. The default value is white ("#ffffff").
#' @param ... US spellings of the arguments above: `color_rgba` and
#' `background_color`. Other argument names give an error.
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
rgba_to_rgb <- function(colour_rgba, background_colour = "#ffffff", ...) {
  apply_us_spellings(
    list(...),
    c(color_rgba = "colour_rgba", background_color = "background_colour")
  )

  if (!is.numeric(colour_rgba) || length(colour_rgba) != 4) {
    monochromeR_stop(
      c(
        paste(
          "{.arg colour_rgba} must be vector of length 4:",
          "{.code c(red value, green value, blue value, alpha)}."
        ),
        "i" = "All colour values must be between 0 and 255.",
        "i" = "Alpha must be between 0 and 1."
      ),
      class = "rgba_length"
    )
  }

  colour_to_rgb(colour_rgba[1:3], "colour_rgba")

  alpha <- colour_rgba[4]
  if (is.na(alpha) || alpha < 0 || alpha > 1) {
    monochromeR_stop(
      c(
        paste(
          "The alpha value you provided in {.arg colour_rgba} ({alpha})",
          "is not between 0 and 1."
        ),
        "i" = paste(
          "Alpha must be between 0 (transparent) and 1 (opaque),",
          "e.g. {.code c(52, 46, 39, 0.8)}."
        )
      ),
      class = "alpha_range"
    )
  }

  bg_col_rgb <- colour_to_rgb(background_colour, "background_colour")

  # get new colour
  new_col <- matrix(
    c(
      (1 - alpha) * bg_col_rgb[1] + alpha * colour_rgba[1],
      (1 - alpha) * bg_col_rgb[2] + alpha * colour_rgba[2],
      (1 - alpha) * bg_col_rgb[3] + alpha * colour_rgba[3]
    ),
    nrow = 3,
    ncol = 1,
    dimnames = list(c("red", "green", "blue"))
  )
  return(new_col)
}


#' Converts RGB values to hex colour code
#'
#' @param x Red, green and blue values between 0 and 255: either a vector of
#' length 3 (e.g. `c(15, 75, 99)`) or the matrix returned by [rgba_to_rgb()].
#'
#' @return A corresponding hex colour code
#' @export
#'
#' @examples temp_rgb_matrix <- rgba_to_rgb(c(52, 46, 39, 0.8))
#' rgb_to_hex(temp_rgb_matrix)
#'
#' rgb_to_hex(c(15, 75, 99))
#'
rgb_to_hex <- function(x) {
  if (!is.numeric(x) || length(x) != 3) {
    monochromeR_stop(
      paste(
        "{.arg x} must be red, green and blue values between 0 and 255",
        "(e.g. {.code c(15, 75, 99)})."
      ),
      class = "rgb_length"
    )
  }
  # rgb() truncates values to whole numbers before checking them, so floating
  # point error from blending (e.g. 255.00000000000003) is fine: check the
  # same truncated values
  colour_to_rgb(trunc(as.vector(x)), "x")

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
hex_to_rgb <- function(x) {
  if (!is.character(x)) {
    monochromeR_stop(
      paste(
        "{.arg x} must be hex colour codes (e.g. \"#ffffff\") and/or",
        "recognised colour names (e.g. \"white\")."
      ),
      class = "colour_type"
    )
  }
  colours_to_hex(x, "x")

  rgb_matrix <- grDevices::col2rgb(x, alpha = FALSE)

  rgb_strings <- paste0(
    "r = ",
    rgb_matrix["red", ],
    ", g = ",
    rgb_matrix["green", ],
    ", b = ",
    rgb_matrix["blue", ]
  )
  names(rgb_strings) <- names(x)

  rgb_strings
}


#' rgba_to_hex
#'
#' @param colour_rgba A vector of length 4: c(red value, green value, blue value, alpha).
#' All colour values must be between 0 and 255. Alpha must be between 0 and 1.
#' @param background_colour Defaults to white. Users can specify a different colour to get
#' the hex code for their original colour blended with a specified background colour.
#' `background_colour` must either be a recognised colour name (e.g. "white"),
#' a hex colour code (e.g. "#ffffff") or vector of length 3 (red value, green value, blue value),
#' with all values between 0 and 255. The default value is white ("#ffffff").
#' @param ... US spellings of the arguments above: `color_rgba` and
#' `background_color`. Other argument names give an error.
#'
#' @return Returns the corresponding hex colour code
#' @export
#'
#' @examples rgba_to_hex(c(52, 46, 39, 0.8))
#'
#' rgba_to_hex(c(52, 46, 39, 0.8), "blue")
#'
#' rgba_to_hex(c(52, 46, 39, 0.8), "#032cfc")
#'
rgba_to_hex <- function(colour_rgba, background_colour = "#ffffff", ...) {
  apply_us_spellings(
    list(...),
    c(color_rgba = "colour_rgba", background_color = "background_colour")
  )

  new_col <- rgba_to_rgb(colour_rgba, background_colour)

  new_col_hex <- rgb_to_hex(new_col)

  return(new_col_hex)
}
