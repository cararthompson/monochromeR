#' Generate a monochrome palette
#'
#' This function allows users generate a monochrome colour palette
#' containing any number of colours, starting from the colour they specify. The `modification`
#' parameter can be set to make the palette go darker, lighter, or both
#' ways from the starting colour. The function also allows users to create
#' a palette that goes from one colour to another, by giving a colour as the
#' `modification` (e.g. `generate_palette("red", "blue")`).
#'
#'
#' @param colour The starting colour for the palette, which must be either be a recognised colour name (e.g. "white"),
#' a hex colour code (e.g. "#ffffff") or vector of length 3 (red value, green value, blue value, e.g. c(15, 75, 99)),
#' with all values between 0 and 255.
#' @param modification Which way to take the palette: "go_darker",
#' "go_lighter", "go_both_ways", or a colour to blend towards (a recognised
#' colour name, hex colour code or vector of length 3, e.g. "blue"). "blend"
#' also works, together with a `blend_colour`.
#' With "go_both_ways", an odd `n_colours` puts the starting colour in the middle of the
#' palette; an even `n_colours` splits it, giving `n_colours / 2` lighter and
#' `n_colours / 2` darker colours either side of it.
#' @param n_colours Number of colours (levels) required in the palette. Defaults to 3.
#' A warning is given if the palette can't go in the requested direction (e.g.
#' going lighter from white, or darker from black), as its colours would be identical.
#' @param blend_colour Optional. Another way to give the colour to blend
#' towards; `generate_palette("red", blend_colour = "blue")` is the same as
#' `generate_palette("red", "blue")`. If you also give a "go_darker",
#' "go_lighter" or "go_both_ways" `modification`, `blend_colour` takes
#' priority, with a message.
#' Can be either be a recognised colour name (e.g. "white"),
#' a hex colour code (e.g. "#ffffff") or vector of length 3 (red value, green value, blue value, e.g. c(15, 75, 99)),
#' with all values between 0 and 255.
#' @param view_palette Logical. `view_palette = TRUE` displays the palette in the plot window.
#' @param view_labels Logical. If view_palette is set to TRUE, view_labels = FALSE determines whether or
#' not the hex colour codes are shown on the palette displayed in the plot window.
#' Setting `view_labels` or `view_contrast` when they have no effect (e.g.
#' with `view_palette = FALSE`) gives a message.
#' @param view_contrast Logical. If `view_palette` and `view_labels` are TRUE,
#' `view_contrast = TRUE` (the default) adds each colour's contrast ratio with black
#' and white text to the labels. See [view_palette()].
#' @param ... US spellings of the arguments above: `color`, `n_colors` and
#' `blend_color`. Other argument names give an error.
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
#' generate_palette("red", "blue", n_colours = 6, view_palette = TRUE)
#'
generate_palette <- function(
  colour,
  modification,
  n_colours = 3,
  blend_colour = NULL,
  view_palette = FALSE,
  view_labels = TRUE,
  view_contrast = TRUE,
  ...
) {
  apply_us_spellings(
    list(...),
    c(color = "colour", n_colors = "n_colours", blend_color = "blend_colour")
  )

  col_rgb <- colour_to_rgb(colour, "colour")
  check_n_colours(n_colours)
  check_flag(view_palette)
  check_flag(view_labels)
  check_flag(view_contrast)
  inform_unused_view_args(
    view_palette,
    view_labels,
    labels_set = !missing(view_labels),
    contrast_set = !missing(view_contrast)
  )

  resolved <- resolve_modification(
    if (missing(modification)) NULL else modification,
    blend_colour
  )
  modification <- resolved$modification
  bg_col <- switch(
    modification,
    go_darker = "black",
    go_lighter = "white",
    blend = resolved$blend_rgb
  )

  generated_palette <- c()

  if (modification == "go_both_ways") {
    # Take every other alpha value from an evenly spaced sequence. With an odd
    # n_colours, this keeps alpha = 1 (the starting colour), which sits in the
    # middle of the palette. With an even n_colours, the starting colour is
    # split, with n_colours/2 colours either side of it.
    # Note: for odd n_colours, these alpha values are identical (to the last
    # floating point bit) to those used before the even-number change.
    all_alphas <- seq(from = 1, to = 0.2, length.out = n_colours)
    side_alphas <- all_alphas[seq(
      from = 2 - n_colours %% 2,
      to = n_colours,
      by = 2
    )]
    lighter_alphas <- rev(side_alphas)
    darker_alphas <- if (n_colours %% 2 == 1) side_alphas[-1] else side_alphas

    for (alpha_value in lighter_alphas) {
      generated_palette <- c(
        generated_palette,
        rgba_to_hex(c(col_rgb, alpha_value), "white")
      )
    }
    for (alpha_value in darker_alphas) {
      generated_palette <- c(
        generated_palette,
        rgba_to_hex(c(col_rgb, alpha_value), "black")
      )
    }
  } else {
    alpha_values <- seq(from = 1, to = 0.2, length.out = n_colours)
    for (alpha_value in alpha_values) {
      generated_palette <- c(
        generated_palette,
        rgba_to_hex(c(col_rgb, alpha_value), bg_col)
      )
    }
  }

  warn_if_no_room(
    col_rgb,
    modification,
    n_colours,
    blend_rgb = resolved$blend_rgb,
    blend_arg = resolved$blend_arg
  )

  if (view_palette) {
    print(build_palette_plot(
      generated_palette,
      view_labels = view_labels,
      view_contrast = view_contrast
    ))
  }

  return(generated_palette)
}

# Work out which way the palette goes, from `modification` (NULL if missing)
# and `blend_colour`. Returns a list with:
# - modification: "go_darker", "go_lighter", "go_both_ways" or "blend"
# - blend_rgb: the rgb values to blend towards (NULL unless blending)
# - blend_arg: the argument the blend colour came from, for warnings
resolve_modification <- function(
  modification,
  blend_colour,
  call = rlang::caller_env()
) {
  directions <- c("go_darker", "go_lighter", "go_both_ways")
  is_direction <- is.character(modification) &&
    length(modification) == 1 &&
    modification %in% directions

  if (!is.null(blend_colour)) {
    blend_rgb <- colour_to_rgb(blend_colour, "blend_colour", call = call)
    if (is_direction) {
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
    } else if (!is.null(modification) && !identical(modification, "blend")) {
      if (!looks_like_colour(modification)) {
        abort_invalid_modification(modification, directions, call)
      }
      mr_abort(
        c(
          paste(
            "You supplied two colours to blend towards: {.arg modification}",
            "and {.arg blend_colour}."
          ),
          "i" = paste(
            "Please supply just one, e.g.",
            "{.code generate_palette(\"red\", \"blue\")}."
          )
        ),
        class = "modification_clash",
        call = call
      )
    }
    return(list(
      modification = "blend",
      blend_rgb = blend_rgb,
      blend_arg = "blend_colour"
    ))
  }

  if (is.null(modification)) {
    mr_abort(
      c(
        paste(
          "Please tell me which way to take the palette with",
          "{.arg modification}."
        ),
        "i" = paste(
          "Use \"go_darker\", \"go_lighter\" or \"go_both_ways\", or a colour",
          "to blend towards (e.g. {.code generate_palette(\"red\", \"blue\")})."
        )
      ),
      class = "missing_modification",
      call = call
    )
  }

  if (identical(modification, "blend")) {
    mr_abort(
      c(
        paste(
          "To use {.code modification = \"blend\"}, please also supply a",
          "{.arg blend_colour}."
        ),
        "i" = paste(
          "Or give the colour to blend towards as {.arg modification},",
          "e.g. {.code generate_palette(\"red\", \"blue\")}."
        )
      ),
      class = "blend_without_colour",
      call = call
    )
  }

  if (is_direction) {
    return(list(
      modification = modification,
      blend_rgb = NULL,
      blend_arg = NULL
    ))
  }

  if (looks_like_colour(modification)) {
    return(list(
      modification = "blend",
      blend_rgb = colour_to_rgb(modification, "modification", call = call),
      blend_arg = "modification"
    ))
  }

  abort_invalid_modification(modification, directions, call)
}

abort_invalid_modification <- function(modification, directions, call) {
  hint <- NULL
  if (is.character(modification) && length(modification) == 1) {
    distances <- utils::adist(modification, directions, ignore.case = TRUE)
    if (min(distances) <= 3) {
      closest <- directions[which.min(distances)]
      hint <- c("i" = "Did you mean {.val {closest}}?")
    }
  }
  mr_abort(
    c(
      paste(
        "{.arg modification} must be one of the following: \"go_darker\",",
        "\"go_lighter\", \"go_both_ways\", or a colour to blend towards",
        "(e.g. \"blue\")."
      ),
      "x" = supplied_description(modification),
      hint
    ),
    class = "modification",
    call = call
  )
}

# Warn when the palette can't go in the requested direction, e.g. lighter than
# white or darker than black, so some or all of its colours are identical
warn_if_no_room <- function(
  col_rgb,
  modification,
  n_colours,
  blend_rgb = NULL,
  blend_arg = "blend_colour"
) {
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
        "{.arg colour} and {.arg {blend_arg}} are the same, so all the",
        "colours in your palette are {.val {col_hex}}."
      ),
      "i" = paste(
        "To create a palette that goes from one colour to another, choose a",
        "different {.arg {blend_arg}}."
      )
    )
  }

  if (!is.null(no_room_msg)) {
    mr_warn(no_room_msg, class = "no_room")
  }

  invisible()
}
