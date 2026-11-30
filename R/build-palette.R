# Palette calculations --------------------------------------------------------
#
# The internal helpers behind generate_palette(). Each one only calculates:
# no validation, messages or plotting.
#
# Every palette colour is the starting colour laid over a background colour
# (white, black or the blend colour) at a given alpha. Alpha 1 is the
# starting colour itself; lower alphas are closer to the background.

white_rgb <- c(r = 255, g = 255, b = 255)
black_rgb <- c(r = 0, g = 0, b = 0)

# The palette's hex codes, from the starting colour's rgb values and a
# resolved modification ("go_darker", "go_lighter", "go_both_ways" or "blend")
build_palette <- function(col_rgb, modification, n_colours, blend_rgb = NULL) {
  if (modification == "go_both_ways") {
    alphas <- both_ways_alphas(n_colours)
    return(c(
      blend_colours(col_rgb, alphas$lighter, white_rgb),
      blend_colours(col_rgb, alphas$darker, black_rgb)
    ))
  }

  background_rgb <- switch(
    modification,
    go_darker = black_rgb,
    go_lighter = white_rgb,
    blend = blend_rgb
  )
  blend_colours(col_rgb, palette_alphas(n_colours), background_rgb)
}

# Evenly spaced alphas from 1 (the starting colour) to 0.2
palette_alphas <- function(n_colours) {
  seq(from = 1, to = 0.2, length.out = n_colours)
}

# Alphas for the lighter (over white) and darker (over black) halves of a
# "go_both_ways" palette, in palette order.
#
# Takes every other alpha from palette_alphas(). With an odd n_colours, this
# keeps alpha = 1 (the starting colour), which sits in the middle of the
# palette. With an even n_colours, the starting colour is split, with
# n_colours / 2 colours either side of it.
# Note: for odd n_colours, these alpha values are identical (to the last
# floating point bit) to those used before the even-number change.
both_ways_alphas <- function(n_colours) {
  all_alphas <- palette_alphas(n_colours)
  side_alphas <- all_alphas[seq(
    from = 2 - n_colours %% 2,
    to = n_colours,
    by = 2
  )]
  list(
    lighter = rev(side_alphas),
    darker = if (n_colours %% 2 == 1) side_alphas[-1] else side_alphas
  )
}

# Hex codes for the starting colour laid over a background at each alpha.
# Vectorised over `alphas`. The arithmetic is the same, in the same order, as
# rgba_to_rgb(), so the results are identical to calling rgba_to_hex() for
# each alpha. grDevices::rgb() truncates to whole numbers rather than rounding.
blend_colours <- function(col_rgb, alphas, background_rgb) {
  blend_channel <- function(channel) {
    (1 - alphas) * background_rgb[[channel]] + alphas * col_rgb[[channel]]
  }
  grDevices::rgb(
    blend_channel("r"),
    blend_channel("g"),
    blend_channel("b"),
    maxColorValue = 255
  )
}
