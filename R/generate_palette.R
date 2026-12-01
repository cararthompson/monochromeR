#' Generate a monochrome palette
#'
#' This function allows users generate a monochrome colour palette
#' containing any number of colours, starting from the colour they specify.
#' The `modification` parameter can be set to make the palette go darker,
#' lighter, or both ways from the starting colour. The function also allows
#' users to create a palette that goes from one colour to another, by giving a
#' colour as the `modification` (e.g. `generate_palette("red", "blue")`).
#'
#' @param colour The starting colour for the palette, which must be either a
#' recognised colour name (e.g. "white"), a hex colour code (e.g. "#ffffff")
#' or vector of length 3 (red value, green value, blue value, e.g.
#' `c(15, 75, 99)`), with all values between 0 and 255.
#' @param modification Which way to take the palette: "go_darker",
#' "go_lighter", "go_both_ways", or a colour to blend towards (a recognised
#' colour name, hex colour code or vector of length 3, e.g. "blue"). "blend"
#' also works, together with a `blend_colour`.
#' With "go_both_ways", an odd `n_colours` puts the starting colour in the
#' middle of the palette; an even `n_colours` splits it, giving
#' `n_colours / 2` lighter and `n_colours / 2` darker colours either side of
#' it.
#' @param n_colours Number of colours (levels) required in the palette: a
#' whole number of 1 or more. Defaults to 3. A warning is given if the palette
#' can't go in the requested direction (e.g. going lighter from white, or
#' darker from black), as its colours would be identical.
#' @param blend_colour Optional. Another way to give the colour to blend
#' towards; `generate_palette("red", blend_colour = "blue")` is the same as
#' `generate_palette("red", "blue")`. If you also give a "go_darker",
#' "go_lighter" or "go_both_ways" `modification`, `blend_colour` takes
#' priority, with a message. Can be either a recognised colour name (e.g.
#' "white"), a hex colour code (e.g. "#ffffff") or vector of length 3 (red
#' value, green value, blue value, e.g. `c(15, 75, 99)`), with all values
#' between 0 and 255.
#' @param view_palette Logical. `view_palette = TRUE` displays the palette in
#' the plot window.
#' @param view_labels Logical. If `view_palette` is set to TRUE,
#' `view_labels` determines whether or not the hex colour codes are shown on
#' the palette displayed in the plot window. Setting `view_labels` or
#' `view_contrast` when they have no effect (e.g. with
#' `view_palette = FALSE`) gives a message.
#' @param view_contrast Logical. If `view_palette` and `view_labels` are TRUE,
#' `view_contrast = TRUE` (the default) adds each colour's contrast ratio with
#' the label colours to the labels. See [view_palette()].
#' @param contrast_colours The colours the labels are written in, and that
#' the contrast ratios are calculated against: one or two recognised colour
#' names and/or hex colour codes. Defaults to `c("black", "white")`. See
#' [view_palette()].
#' @param ... US spellings of the arguments above: `color`, `n_colors`,
#' `blend_color` and `contrast_colors`. Other argument names give an error.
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
  contrast_colours = c("black", "white"),
  ...
) {
  apply_us_spellings(
    list(...),
    c(
      color = "colour",
      n_colors = "n_colours",
      blend_color = "blend_colour",
      contrast_colors = "contrast_colours"
    )
  )

  col_rgb <- colour_to_rgb(colour, "colour")
  check_n_colours(n_colours)
  check_flag(view_palette)
  check_flag(view_labels)
  check_flag(view_contrast)
  check_contrast_colours(contrast_colours)
  inform_unused_view_args(
    view_palette,
    view_labels,
    labels_set = !missing(view_labels),
    contrast_set = !missing(view_contrast),
    contrast_colours_set = !missing(contrast_colours)
  )

  resolved <- resolve_modification(
    if (missing(modification)) NULL else modification,
    blend_colour
  )
  if (resolved$blend_overrides_direction) {
    inform_blend_override()
  }

  palette <- build_palette(
    col_rgb,
    resolved$modification,
    n_colours,
    blend_rgb = resolved$blend_rgb
  )

  warn_if_no_room(
    col_rgb,
    resolved$modification,
    n_colours,
    blend_rgb = resolved$blend_rgb,
    blend_arg = resolved$blend_arg
  )

  if (view_palette) {
    print(build_palette_plot(
      palette,
      view_labels = view_labels,
      view_contrast = view_contrast,
      contrast_colours = contrast_colours
    ))
  }

  palette
}

# Work out which way the palette goes, from `modification` (NULL if missing)
# and `blend_colour`. Returns a list with:
# - modification: "go_darker", "go_lighter", "go_both_ways" or "blend"
# - blend_rgb: the rgb values to blend towards (NULL unless blending)
# - blend_arg: the argument the blend colour came from, for warnings
# - blend_overrides_direction: TRUE if blend_colour overrode a go_* keyword
# Errors if they can't be resolved.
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
    if (
      !is_direction &&
        !is.null(modification) &&
        !identical(modification, "blend")
    ) {
      if (!looks_like_colour(modification)) {
        stop_invalid_modification(modification, directions, call)
      }
      monochromeR_stop(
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
      blend_arg = "blend_colour",
      blend_overrides_direction = is_direction
    ))
  }

  if (is.null(modification)) {
    monochromeR_stop(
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
    monochromeR_stop(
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
      blend_arg = NULL,
      blend_overrides_direction = FALSE
    ))
  }

  if (looks_like_colour(modification)) {
    return(list(
      modification = "blend",
      blend_rgb = colour_to_rgb(modification, "modification", call = call),
      blend_arg = "modification",
      blend_overrides_direction = FALSE
    ))
  }

  stop_invalid_modification(modification, directions, call)
}

inform_blend_override <- function() {
  monochromeR_inform(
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
}

stop_invalid_modification <- function(modification, directions, call) {
  hint <- NULL
  if (is.character(modification) && length(modification) == 1) {
    distances <- utils::adist(modification, directions, ignore.case = TRUE)
    if (min(distances) <= 3) {
      hint <- c(
        "i" = "Did you mean {.val {directions[which.min(distances)]}}?"
      )
    }
  }
  monochromeR_stop(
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

# No room to go lighter / darker ----------------------------------------------

# Warn when the palette can't go in the requested direction, e.g. lighter than
# white or darker than black, so some or all of its colours are identical
warn_if_no_room <- function(
  col_rgb,
  modification,
  n_colours,
  blend_rgb = NULL,
  blend_arg = "blend_colour"
) {
  reason <- no_room_reason(col_rgb, modification, n_colours, blend_rgb)
  if (is.null(reason)) {
    return(invisible())
  }

  monochromeR_warn(
    no_room_message(reason),
    class = "no_room",
    .envir = rlang::env(col_hex = rgb_to_hex(col_rgb), blend_arg = blend_arg)
  )
  invisible()
}

# Why some or all of the palette's colours are identical, or NULL if they
# aren't
no_room_reason <- function(
  col_rgb,
  modification,
  n_colours,
  blend_rgb = NULL
) {
  if (n_colours < 2) {
    return(NULL)
  }

  is_white <- all(col_rgb == 255)
  is_black <- all(col_rgb == 0)

  if (modification == "go_lighter" && is_white) {
    "lighter_than_white"
  } else if (modification == "go_darker" && is_black) {
    "darker_than_black"
  } else if (modification == "go_both_ways" && is_white) {
    "lighter_half"
  } else if (modification == "go_both_ways" && is_black) {
    "darker_half"
  } else if (modification == "blend" && all(col_rgb == blend_rgb)) {
    "same_colour"
  }
}

# The warning text for each no_room_reason(). warn_if_no_room() supplies
# `col_hex` and `blend_arg` when it interpolates it.
no_room_message <- function(reason) {
  switch(
    reason,
    lighter_than_white = c(
      paste(
        "There are no colours lighter than white, so all the colours in your",
        "palette are {.val {col_hex}}."
      ),
      "i" = paste(
        "To create a palette from white, try",
        "{.code modification = \"go_darker\"} or supply a {.arg blend_colour}."
      )
    ),
    darker_than_black = c(
      paste(
        "There are no colours darker than black, so all the colours in your",
        "palette are {.val {col_hex}}."
      ),
      "i" = paste(
        "To create a palette from black, try",
        "{.code modification = \"go_lighter\"} or supply a {.arg blend_colour}."
      )
    ),
    lighter_half = c(
      paste(
        "There are no colours lighter than white, so the lighter half of your",
        "palette is all {.val {col_hex}}."
      ),
      "i" = paste(
        "To create a palette from white, try",
        "{.code modification = \"go_darker\"}."
      )
    ),
    darker_half = c(
      paste(
        "There are no colours darker than black, so the darker half of your",
        "palette is all {.val {col_hex}}."
      ),
      "i" = paste(
        "To create a palette from black, try",
        "{.code modification = \"go_lighter\"}."
      )
    ),
    same_colour = c(
      paste(
        "{.arg colour} and {.arg {blend_arg}} are the same, so all the",
        "colours in your palette are {.val {col_hex}}."
      ),
      "i" = paste(
        "To create a palette that goes from one colour to another, choose a",
        "different {.arg {blend_arg}}."
      )
    )
  )
}
