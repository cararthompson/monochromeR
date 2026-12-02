# Note: grDevices::rgb(..., maxColorValue = 255) truncates rather than rounds,
# so floating point error can knock a channel down by 1 (e.g. 50.99999 -> 0x32).
# These values are what the package has always produced.
red_lighter_5 <- c("#FF0000", "#FF3232", "#FF6666", "#FF9999", "#FFCCCC")
red_darker_5 <- c("#FF0000", "#CC0000", "#990000", "#650000", "#330000")

# go_darker / go_lighter ------------------------------------------------------

test_that("go_lighter blends towards white", {
  expect_equal(
    generate_palette("red", "go_lighter", n_colours = 5),
    red_lighter_5
  )
})

test_that("go_darker blends towards black", {
  expect_equal(
    generate_palette("red", "go_darker", n_colours = 5),
    red_darker_5
  )
})

test_that("palette always starts with the input colour", {
  expect_equal(
    generate_palette("red", "go_lighter", n_colours = 2),
    c("#FF0000", "#FFCCCC")
  )
  expect_equal(generate_palette("red", "go_darker", n_colours = 1), "#FF0000")
})

test_that("n_colours defaults to 3", {
  expect_equal(
    generate_palette("red", "go_lighter"),
    c("#FF0000", "#FF6666", "#FFCCCC")
  )
  expect_equal(
    generate_palette("red", "go_lighter"),
    generate_palette("red", "go_lighter", n_colours = 3)
  )
  expect_length(generate_palette("red", "go_both_ways"), 3)
  expect_length(
    suppressMessages(generate_palette("red", blend_colour = "blue")),
    3
  )
})

test_that("n_colors still works now that n_colours has a default", {
  expect_length(generate_palette("red", "go_lighter", n_colors = 5), 5)
})

test_that("returns a character vector of the requested length", {
  for (n in c(1, 3, 10)) {
    out <- generate_palette("steelblue", "go_darker", n_colours = n)
    expect_type(out, "character")
    expect_length(out, n)
  }
})

test_that("colour can be a name, hex code or rgb vector", {
  expected <- c("#0F4B63", "#092D3B", "#030F13")
  expect_equal(
    generate_palette(c(15, 75, 99), "go_darker", n_colours = 3),
    expected
  )
  expect_equal(
    generate_palette("#0F4B63", "go_darker", n_colours = 3),
    expected
  )
  expect_equal(
    generate_palette("#FF0000", "go_lighter", n_colours = 5),
    generate_palette("red", "go_lighter", n_colours = 5)
  )
})

# go_both_ways ----------------------------------------------------------------

test_that("go_both_ways goes lighter then darker, input colour in the middle", {
  expect_equal(
    generate_palette("red", "go_both_ways", n_colours = 5),
    c("#FFCCCC", "#FF6666", "#FF0000", "#990000", "#330000")
  )
})

test_that("go_both_ways with an even n_colours splits the input colour", {
  expect_equal(
    generate_palette("red", "go_both_ways", n_colours = 2),
    c("#FFCCCC", "#330000")
  )
  expect_equal(
    generate_palette("red", "go_both_ways", n_colours = 4),
    c("#FFCCCC", "#FF4343", "#BB0000", "#330000")
  )
  expect_equal(
    generate_palette("red", "go_both_ways", n_colours = 6),
    c("#FFCCCC", "#FF7A7A", "#FF2828", "#D60000", "#840000", "#330000")
  )
  expect_false(
    "#FF0000" %in% generate_palette("red", "go_both_ways", n_colours = 4)
  )
})

test_that("go_both_ways with an odd n_colours is unchanged from v0.2.0", {
  # The pre-0.3.0 algorithm, kept here to prove odd-n palettes are identical
  old_go_both_ways <- function(colour, n_colours) {
    col_rgb <- colour_to_rgb(colour, "colour")
    alpha_values <- seq(
      from = 1,
      to = 0.2,
      length.out = floor(n_colours / 2) + 1
    )
    generated_palette <- c()
    for (alpha_value in sort(alpha_values)) {
      generated_palette <- c(
        generated_palette,
        rgba_to_hex(c(col_rgb, alpha_value), "white")
      )
    }
    for (alpha_value in alpha_values) {
      generated_palette <- c(
        generated_palette,
        rgba_to_hex(c(col_rgb, alpha_value), "black")
      )
    }
    unique(generated_palette)[1:n_colours]
  }

  for (colour in list("red", "steelblue", c(15, 75, 99), "#89973d")) {
    for (n in seq(1, 15, by = 2)) {
      expect_equal(
        generate_palette(colour, "go_both_ways", n_colours = n),
        old_go_both_ways(colour, n)
      )
    }
  }
})

test_that("go_both_ways is symmetric in lightness around the input colour", {
  for (n in 2:9) {
    out <- generate_palette("red", "go_both_ways", n_colours = n)
    k <- floor(n / 2)
    lighter <- grDevices::col2rgb(out[seq_len(k)])["green", ]
    darker <- grDevices::col2rgb(rev(out)[seq_len(k)])["red", ]
    # amount blended with white on one side == amount blended with black on the
    # other, give or take 1 because rgb() truncates rather than rounds
    expect_true(all(abs(unname(255 - darker) - unname(lighter)) <= 1))
  }
})

test_that("go_both_ways with a single colour returns the input colour", {
  expect_equal(
    generate_palette("red", "go_both_ways", n_colours = 1),
    "#FF0000"
  )
})

test_that("go_both_ways returns the requested number of colours", {
  expect_length(
    generate_palette(c(15, 75, 99), "go_both_ways", n_colours = 12),
    12
  )
})

test_that("go_both_ways never returns NA, even for very light/dark colours", {
  white <- suppressWarnings(generate_palette(
    "white",
    "go_both_ways",
    n_colours = 4
  ))
  expect_equal(white, c("#FFFFFF", "#FFFFFF", "#BBBBBB", "#333333"))

  for (colour in c("white", "black", "#fafafa")) {
    for (n in 1:12) {
      out <- suppressWarnings(generate_palette(
        colour,
        "go_both_ways",
        n_colours = n
      ))
      expect_length(out, n)
      expect_false(anyNA(out))
    }
  }
})

# blend -----------------------------------------------------------------------

test_that("blend_colour blends from colour towards blend_colour", {
  expect_no_message(
    out <- generate_palette("red", blend_colour = "blue", n_colours = 3)
  )
  expect_equal(out, c("#FF0000", "#990066", "#3300CC"))
  expect_no_message(
    generate_palette("red", "blend", n_colours = 3, blend_colour = "blue")
  )
})

test_that("a colour as the modification blends towards it", {
  expected <- c("#FF0000", "#990066", "#3300CC")
  expect_no_message(out <- generate_palette("red", "blue", n_colours = 3))
  expect_equal(out, expected)
  expect_equal(generate_palette("red", "#0000FF", n_colours = 3), expected)
  expect_equal(generate_palette("red", c(0, 0, 255), n_colours = 3), expected)
  expect_equal(
    generate_palette("red", "blue", n_colours = 3),
    generate_palette("red", blend_colour = "blue", n_colours = 3)
  )
  expect_equal(
    generate_palette(c(15, 75, 99), "#e8b92f", n_colours = 6),
    generate_palette(c(15, 75, 99), blend_colour = "#e8b92f", n_colours = 6)
  )
})

test_that("blending towards an out-of-range rgb colour errors", {
  expect_error(
    generate_palette("red", c(0, 0, 300)),
    class = "monochromeR_error_rgb_range"
  )
})

test_that("a colour modification and a blend_colour together error", {
  expect_error(
    generate_palette("red", "green", blend_colour = "blue"),
    class = "monochromeR_error_modification_clash"
  )
  expect_error(
    generate_palette("red", "go_sideways", blend_colour = "blue"),
    class = "monochromeR_error_modification"
  )
})

test_that("blend_colour can be a hex code or rgb vector", {
  expected <- c("#FF0000", "#990066", "#3300CC")
  expect_equal(
    suppressMessages(generate_palette(
      "red",
      blend_colour = "#0000FF",
      n_colours = 3
    )),
    expected
  )
  expect_equal(
    suppressMessages(generate_palette(
      "red",
      blend_colour = c(0, 0, 255),
      n_colours = 3
    )),
    expected
  )
})

test_that("blend_colour overrides the modification argument", {
  expect_message(
    out <- generate_palette(
      "red",
      "go_darker",
      n_colours = 3,
      blend_colour = "blue"
    ),
    class = "monochromeR_message_blend"
  )
  expect_equal(out, c("#FF0000", "#990066", "#3300CC"))
})

test_that("modification = 'blend' without blend_colour errors", {
  expect_error(
    generate_palette("red", "blend", n_colours = 3),
    class = "monochromeR_error_blend_without_colour"
  )
})

# US spelling -----------------------------------------------------------------

test_that("US spelling arguments are accepted", {
  expect_equal(
    generate_palette(color = "red", modification = "go_lighter", n_colors = 5),
    red_lighter_5
  )
  expect_equal(
    suppressMessages(generate_palette(
      "red",
      n_colours = 3,
      blend_color = "blue"
    )),
    c("#FF0000", "#990066", "#3300CC")
  )
})

# Validation ------------------------------------------------------------------

test_that("invalid modification errors", {
  expect_error(
    generate_palette("red", "go_sideways", n_colours = 3),
    class = "monochromeR_error_modification"
  )
  expect_error(
    generate_palette("red", c("go_darker", "go_lighter")),
    class = "monochromeR_error_modification"
  )
  expect_error(
    generate_palette("red", NA),
    class = "monochromeR_error_modification"
  )
  expect_error(
    generate_palette("red", c(1, 2)),
    class = "monochromeR_error_modification"
  )
})

test_that("missing modification without blend_colour errors", {
  expect_error(
    generate_palette("red", n_colours = 3),
    class = "monochromeR_error_missing_modification"
  )
})

test_that("n_colours must be a whole number of 1 or more", {
  for (bad in list(0, -1, 2.5, NA, Inf, "5", c(3, 4), NULL)) {
    expect_error(
      generate_palette("red", "go_darker", n_colours = bad),
      class = "monochromeR_error_n_colours"
    )
  }
  expect_length(generate_palette("red", "go_darker", n_colours = 1), 1)
  expect_length(generate_palette("red", "go_darker", n_colours = 4L), 4)
  expect_length(generate_palette("red", "go_darker", n_colours = 4.0), 4)
})

test_that("logical arguments must be TRUE or FALSE", {
  expect_error(
    generate_palette("red", "go_darker", view_palette = "yes"),
    class = "monochromeR_error_not_flag"
  )
  expect_error(
    generate_palette("red", "go_darker", view_labels = NA),
    class = "monochromeR_error_not_flag"
  )
  expect_error(
    generate_palette("red", "go_darker", view_contrast = c(TRUE, FALSE)),
    class = "monochromeR_error_not_flag"
  )
})

test_that("view arguments set without view_palette = TRUE give a message", {
  expect_message(
    generate_palette("red", "go_darker", view_labels = FALSE),
    class = "monochromeR_message_unused_argument"
  )
  expect_message(
    generate_palette("red", "go_darker", view_contrast = FALSE),
    class = "monochromeR_message_unused_argument"
  )
  expect_message(
    generate_palette("red", "go_darker", contrast_colours = "navy"),
    class = "monochromeR_message_unused_argument"
  )
  expect_message(
    with_null_device(generate_palette(
      "red",
      "go_darker",
      view_palette = TRUE,
      view_labels = FALSE,
      view_contrast = FALSE
    )),
    class = "monochromeR_message_unused_argument"
  )
})

test_that("view arguments set to their defaults never give a message", {
  # e.g. mcdabench calls generate_palette() like this
  expect_no_message(generate_palette(
    "darkgreen",
    modification = "go_lighter",
    n_colours = 5,
    view_palette = FALSE,
    view_labels = TRUE
  ))
  expect_no_message(generate_palette(
    "red",
    "go_darker",
    view_labels = TRUE,
    view_contrast = TRUE,
    contrast_colours = c("black", "white")
  ))
  expect_no_message(with_null_device(generate_palette(
    "red",
    "go_darker",
    view_palette = TRUE,
    view_labels = FALSE,
    view_contrast = TRUE
  )))
})

test_that("defaults and meaningful settings don't give a message", {
  expect_no_message(generate_palette("red", "go_darker"))
  expect_no_message(with_null_device(
    generate_palette("red", "go_darker", view_palette = TRUE)
  ))
  expect_no_message(with_null_device(
    generate_palette(
      "red",
      "go_darker",
      view_palette = TRUE,
      view_labels = FALSE
    )
  ))
  expect_no_message(with_null_device(generate_palette(
    "red",
    "go_darker",
    view_palette = TRUE,
    view_labels = TRUE,
    view_contrast = FALSE
  )))
})

test_that("invalid colour errors", {
  expect_error(
    generate_palette("foo", "go_darker", n_colours = 3),
    class = "monochromeR_error_colour_name"
  )
  expect_error(
    generate_palette(c(300, 0, 0), "go_darker", n_colours = 3),
    class = "monochromeR_error_rgb_range"
  )
  expect_error(
    generate_palette(c(-1, 0, 0), "go_darker", n_colours = 3),
    class = "monochromeR_error_rgb_range"
  )
  expect_error(
    generate_palette(c(1, 2), "go_darker", n_colours = 3),
    class = "monochromeR_error_colour_type"
  )
})

test_that("invalid blend_colour errors", {
  expect_error(
    generate_palette("red", blend_colour = "foo", n_colours = 3),
    class = "monochromeR_error_colour_name"
  )
  expect_error(
    generate_palette("red", blend_colour = c(1, 2), n_colours = 3),
    class = "monochromeR_error_colour_type"
  )
})

# view_palette argument -------------------------------------------------------

test_that("view_palette = TRUE still returns the palette", {
  out <- with_null_device(
    generate_palette("red", "go_lighter", n_colours = 5, view_palette = TRUE)
  )
  expect_equal(out, red_lighter_5)
})

test_that("view_palette = TRUE draws the palette", {
  skip_if_not_installed("vdiffr")
  vdiffr::expect_doppelganger(
    "generate_palette view labels",
    function() {
      generate_palette(
        "red",
        "go_lighter",
        n_colours = 5,
        view_palette = TRUE,
        view_contrast = FALSE
      )
    }
  )
  vdiffr::expect_doppelganger(
    "generate_palette view no labels",
    function() {
      generate_palette(
        c(15, 75, 99),
        "go_both_ways",
        n_colours = 12,
        view_palette = TRUE,
        view_labels = FALSE
      )
    }
  )
  vdiffr::expect_doppelganger(
    "generate_palette view contrast",
    function() {
      generate_palette(
        "red",
        "go_lighter",
        n_colours = 5,
        view_palette = TRUE,
        view_contrast = TRUE
      )
    }
  )
})

# Warnings when there's no room to go lighter / darker -------------------------

test_that("going lighter from white warns", {
  expect_warning(
    out <- generate_palette("white", "go_lighter"),
    class = "monochromeR_warning_no_room"
  )
  expect_equal(out, rep("#FFFFFF", 3))
  expect_warning(
    generate_palette(c(255, 255, 255), "go_lighter"),
    class = "monochromeR_warning_no_room"
  )
})

test_that("going darker from black warns", {
  expect_warning(
    out <- generate_palette("#000000", "go_darker"),
    class = "monochromeR_warning_no_room"
  )
  expect_equal(out, rep("#000000", 3))
  expect_warning(
    generate_palette(c(0, 0, 0), "go_darker"),
    class = "monochromeR_warning_no_room"
  )
})

test_that("going both ways from white or black warns about the stuck half", {
  expect_warning(
    generate_palette("white", "go_both_ways", n_colours = 5),
    class = "monochromeR_warning_no_room"
  )
  expect_warning(
    generate_palette("black", "go_both_ways", n_colours = 4),
    class = "monochromeR_warning_no_room"
  )
})

test_that("blending a colour with itself warns", {
  expect_warning(
    suppressMessages(generate_palette("red", blend_colour = "#FF0000")),
    class = "monochromeR_warning_no_room"
  )
})

test_that("blending towards the same colour via modification warns", {
  expect_warning(
    generate_palette("red", "#FF0000"),
    class = "monochromeR_warning_no_room"
  )
})

test_that("possible directions don't warn", {
  expect_no_warning(generate_palette("white", "go_darker"))
  expect_no_warning(generate_palette("black", "go_lighter"))
  expect_no_warning(generate_palette("red", "go_both_ways"))
  expect_no_warning(generate_palette("#fefefe", "go_lighter"))
  expect_no_warning(suppressMessages(generate_palette(
    "white",
    blend_colour = "black"
  )))
})

test_that("a single colour palette never warns", {
  expect_no_warning(generate_palette("white", "go_lighter", n_colours = 1))
  expect_no_warning(generate_palette("black", "go_darker", n_colours = 1))
  expect_no_warning(generate_palette("black", "go_both_ways", n_colours = 1))
})

test_that("view_contrast is on by default when viewing the palette", {
  local_mocked_bindings(build_palette_plot = function(
    monochrome_palette,
    view_labels,
    view_contrast,
    contrast_colours
  ) {
    expect_true(view_contrast)
    expect_identical(contrast_colours, c("black", "white"))
    ggplot2::ggplot()
  })
  with_null_device(generate_palette("red", "go_lighter", view_palette = TRUE))
})
