#' Generate a monochrome palette
#'
#' This function allows users generate a monochrome colour palette
#' containing any number of colours, starting from the colour they specify. The `modification`
#' parameter can be set to make the palette go darker, lighter, or both
#' ways from the starting colour. The function also allows users to create
#' a palette that goes from one colour to another, by providing a `blend_colour`.
#'
#'
#' @param colour The starting colour for the palette, which must be either be a recognised colour name (e.g. "white"),
#' a hex colour code (e.g. "#ffffff") or vector of length 3 (red value, green value, blue value, e.g. c(15, 75, 99)),
#' with all values between 0 and 255.
#' @param modification One of the following: "go_darker", "go_lighter", "go_both_ways", or "blend".
#' If a `blend_colour` is supplied, `modification` is automatically set to "blend".
#' With "go_both_ways", an odd `n_colours` puts the starting colour in the middle of the
#' palette; an even `n_colours` splits it, giving `n_colours / 2` lighter and
#' `n_colours / 2` darker colours either side of it.
#' @param n_colours Number of colours (levels) required in the palette. Defaults to 3.
#' A warning is given if the palette can't go in the requested direction (e.g.
#' going lighter from white, or darker from black), as its colours would be identical.
#' @param blend_colour Optional. Can be either be a recognised colour name (e.g. "white"),
#' a hex colour code (e.g. "#ffffff") or vector of length 3 (red value, green value, blue value, e.g. c(15, 75, 99)),
#' with all values between 0 and 255.
#' @param view_palette Logical. `view_palette = TRUE` displays the palette in the plot window.
#' @param view_labels Logical. If view_palette is set to TRUE, view_labels = FALSE determines whether or
#' not the hex colour codes are shown on the palette displayed in the plot window.
#' @param view_contrast Logical. If `view_palette` and `view_labels` are TRUE,
#' `view_contrast = TRUE` (the default) adds each colour's contrast ratio with black
#' and white text to the labels. See [view_palette()].
#' @param ... Allows for US spelling of color/colour.
#'
#' @return A vector of hex colour codes making up the generated palette
#' @export
#'
#' @examples generate_palette("red",
#'   modification = "go_lighter",
#'   n_colours = 5, view_palette = TRUE, view_labels = TRUE
#' )
#'
#' generate_palette(c(15, 75, 99),
#'   modification = "go_both_ways",
#'   n_colours = 12, view_palette = TRUE, view_labels = FALSE
#' )
#'
#' generate_palette("red",
#'   blend_colour = "blue",
#'   n_colours = 6, view_palette = TRUE
#' )
#'
generate_palette <- function(colour, modification, n_colours = 3,
                             blend_colour = NULL,
                             view_palette = FALSE, view_labels = TRUE,
                             view_contrast = TRUE, ...) {
  # Allows for US spelling input
  check_dots <- list(...)

  if (missing(colour) & "color" %in% names(check_dots)) {
    colour <- check_dots$color
  }

  if (missing(n_colours) & "n_colors" %in% names(check_dots)) {
    n_colours <- check_dots$n_colors
  }

  if ("blend_color" %in% names(check_dots)) {
    blend_colour <- check_dots$blend_color
  }

  col_rgb <- colour_to_rgb(colour, "colour")
  if (!is.null(blend_colour)) {
    bg_col <- colour_to_rgb(blend_colour, "blend_colour")
    mr_inform(
      c(
        paste(
          "Because you supplied a {.arg blend_colour}, the",
          "{.arg modification} variable is set to \"blend\"."
        ),
        "i" = paste(
          "To use other modification options (\"go_darker\", \"go_lighter\"",
          "or \"go_both_ways\"), leave {.arg blend_colour} as {.code NULL}."
        )
      ),
      class = "blend"
    )
    modification <- "blend"
  } else if (modification == "go_darker") {
    bg_col <- "black"
  } else if (modification == "go_lighter") {
    bg_col <- "white"
  }

  modifications <- c("go_darker", "go_lighter", "go_both_ways", "blend")
  if (!modification %in% modifications) {
    mr_abort(
      c(
        paste(
          "{.arg modification} must be one of the following: \"go_darker\",",
          "\"go_lighter\", \"go_both_ways\", or \"blend\"."
        ),
        "x" = "You supplied {.val {modification}}."
      ),
      class = "modification"
    )
  }

  generated_palette <- c()

  if (modification == "go_both_ways") {
    # Take every other alpha value from an evenly spaced sequence. With an odd
    # n_colours, this keeps alpha = 1 (the starting colour), which sits in the
    # middle of the palette. With an even n_colours, the starting colour is
    # split, with n_colours/2 colours either side of it.
    # Note: for odd n_colours, these alpha values are identical (to the last
    # floating point bit) to those used before the even-number change.
    all_alphas <- seq(from = 1, to = 0.2, length.out = n_colours)
    side_alphas <- all_alphas[seq(from = 2 - n_colours %% 2, to = n_colours, by = 2)]
    lighter_alphas <- rev(side_alphas)
    darker_alphas <- if (n_colours %% 2 == 1) side_alphas[-1] else side_alphas

    for (alpha_value in lighter_alphas) {
      generated_palette <- c(generated_palette, rgba_to_hex(c(col_rgb, alpha_value), "white"))
    }
    for (alpha_value in darker_alphas) {
      generated_palette <- c(generated_palette, rgba_to_hex(c(col_rgb, alpha_value), "black"))
    }
  } else {
    alpha_values <- seq(from = 1, to = 0.2, length.out = n_colours)
    for (alpha_value in alpha_values) {
      generated_palette <- c(generated_palette, rgba_to_hex(c(col_rgb, alpha_value), bg_col))
    }
  }

  warn_if_no_room(col_rgb, modification, n_colours,
    blend_rgb = if (modification == "blend") bg_col else NULL
  )

  if (view_palette == TRUE) {
    print(view_palette(generated_palette,
      view_labels = view_labels,
      view_contrast = view_contrast
    ))
  }

  return(generated_palette)
}

# Warn when the palette can't go in the requested direction, e.g. lighter than
# white or darker than black, so some or all of its colours are identical
warn_if_no_room <- function(col_rgb, modification, n_colours, blend_rgb = NULL) {
  if (n_colours < 2) {
    return(invisible())
  }

  is_white <- all(col_rgb == 255)
  is_black <- all(col_rgb == 0)
  col_hex <- rgb_to_hex(col_rgb)

  no_room_msg <- if (modification == "go_lighter" && is_white) {
    c(
      paste(
        "There are no colours lighter than white, so all the colours in your",
        "palette are {.val {col_hex}}."
      ),
      "i" = paste(
        "To create a palette from white, try",
        "{.code modification = \"go_darker\"} or supply a {.arg blend_colour}."
      )
    )
  } else if (modification == "go_darker" && is_black) {
    c(
      paste(
        "There are no colours darker than black, so all the colours in your",
        "palette are {.val {col_hex}}."
      ),
      "i" = paste(
        "To create a palette from black, try",
        "{.code modification = \"go_lighter\"} or supply a {.arg blend_colour}."
      )
    )
  } else if (modification == "go_both_ways" && is_white) {
    c(
      paste(
        "There are no colours lighter than white, so the lighter half of your",
        "palette is all {.val {col_hex}}."
      ),
      "i" = paste(
        "To create a palette from white, try",
        "{.code modification = \"go_darker\"}."
      )
    )
  } else if (modification == "go_both_ways" && is_black) {
    c(
      paste(
        "There are no colours darker than black, so the darker half of your",
        "palette is all {.val {col_hex}}."
      ),
      "i" = paste(
        "To create a palette from black, try",
        "{.code modification = \"go_lighter\"}."
      )
    )
  } else if (modification == "blend" && all(col_rgb == blend_rgb)) {
    c(
      paste(
        "{.arg colour} and {.arg blend_colour} are the same, so all the",
        "colours in your palette are {.val {col_hex}}."
      ),
      "i" = paste(
        "To create a palette that goes from one colour to another, choose a",
        "different {.arg blend_colour}."
      )
    )
  }

  if (!is.null(no_room_msg)) {
    mr_warn(no_room_msg, class = "no_room")
  }

  invisible()
}
