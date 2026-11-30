#' Calculate the contrast ratio between colours
#'
#' Calculates the WCAG 2 contrast ratio between each colour in a palette and a
#' single comparison colour, for example to check whether text in that colour
#' would be readable on each colour in the palette.
#'
#' WCAG guidance recommends a contrast ratio of at least 4.5:1 for normal text
#' (3:1 for large text) to meet level AA, and at least 7:1 (4.5:1 for large
#' text) to meet level AAA. Values are returned unrounded; if you round them
#' before comparing with these thresholds, round down.
#'
#' @param colour The colours to check. Either a vector of recognised colour names
#' and/or hex colour codes (e.g. `c("white", "#0F4B63")`), such as the output of
#' [generate_palette()], or a single vector of length 3 (red value, green value,
#' blue value, e.g. `c(15, 75, 99)`), with all values between 0 and 255.
#' @param against The colour to compare against. Defaults to white. Must be a
#' single recognised colour name (e.g. "black"), hex colour code (e.g. "#000000")
#' or vector of length 3 (red value, green value, blue value), with all values
#' between 0 and 255.
#' @param ... Allows for US spelling of color/colour.
#'
#' @return A numeric vector of contrast ratios, one per colour in `colour`,
#' between 1 (no contrast) and 21 (black vs white). Names of `colour` are kept.
#' @export
#'
#' @examples contrast_ratio("#767676")
#'
#' contrast_ratio(c("unripe" = "#89973d", "ripe" = "#e8b92f", "overripe" = "#a45e41"),
#'   against = "black"
#' )
#'
#' contrast_ratio(generate_palette("steelblue", "go_both_ways", n_colours = 5))
#'
#' contrast_ratio(c(15, 75, 99), against = c(255, 255, 255))
#'
contrast_ratio <- function(colour, against = "white", ...) {
  # Allows for US spelling input
  check_dots <- list(...)

  if (missing(colour) & "color" %in% names(check_dots)) {
    colour <- check_dots$color
  }

  colour_luminance <- relative_luminance(colours_to_hex(colour, "colour"))
  against_luminance <- relative_luminance(
    rgb_to_hex(colour_to_rgb(against, "against"))
  )

  ratio <- (pmax(colour_luminance, against_luminance) + 0.05) /
    (pmin(colour_luminance, against_luminance) + 0.05)

  if (is.character(colour)) {
    names(ratio) <- names(colour)
  }

  ratio
}

# Internal helpers ------------------------------------------------------------

# Validate a vector of colour names / hex codes (or a single rgb vector) with
# the package's usual error messages, and return unnamed hex codes
colours_to_hex <- function(colour, colour_variable_name,
                           call = rlang::caller_env()) {
  to_hex <- function(single_colour) {
    rgb_to_hex(colour_to_rgb(single_colour, colour_variable_name, call = call))
  }
  if (is.character(colour)) {
    vapply(colour, to_hex, character(1), USE.NAMES = FALSE)
  } else {
    to_hex(colour)
  }
}

# Relative luminance of each colour in a vector of hex codes / colour names
# https://www.w3.org/TR/WCAG21/#dfn-relative-luminance
relative_luminance <- function(colour) {
  srgb <- grDevices::col2rgb(colour) / 255
  linear <- ifelse(srgb <= 0.04045, srgb / 12.92, ((srgb + 0.055) / 1.055)^2.4)
  as.vector(c(0.2126, 0.7152, 0.0722) %*% linear)
}

# Format as "4.4:1", rounding down so accessibility thresholds aren't overstated.
# The small offset stops floating point error turning 21 into 20.9.
format_contrast_ratio <- function(ratio) {
  paste0(formatC(floor(ratio * 10 + 1e-9) / 10, format = "f", digits = 1), ":1")
}
