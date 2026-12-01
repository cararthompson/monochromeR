# rgba_to_rgb ------------------------------------------------------------

expected_rgb <- function(r, g, b) {
  matrix(
    c(r, g, b),
    nrow = 3,
    ncol = 1,
    dimnames = list(c("red", "green", "blue"), NULL)
  )
}

test_that("rgba is blended with white by default", {
  expect_equal(rgba_to_rgb(c(52, 46, 39, 0.8)), expected_rgb(92.6, 87.8, 82.2))
})

test_that("background can be a colour name, hex code or rgb vector", {
  expected <- expected_rgb(41.6, 36.8, 82.2)
  expect_equal(rgba_to_rgb(c(52, 46, 39, 0.8), "blue"), expected)
  expect_equal(rgba_to_rgb(c(52, 46, 39, 0.8), "#0000ff"), expected)
  expect_equal(rgba_to_rgb(c(52, 46, 39, 0.8), c(0, 0, 255)), expected)
})

test_that("alpha of 1 returns the original colour and 0 the background", {
  expect_equal(rgba_to_rgb(c(52, 46, 39, 1), "blue"), expected_rgb(52, 46, 39))
  expect_equal(rgba_to_rgb(c(52, 46, 39, 0), "blue"), expected_rgb(0, 0, 255))
})

test_that("US spelling arguments are accepted", {
  expect_equal(
    rgba_to_rgb(color_rgba = c(52, 46, 39, 0.8), background_color = "blue"),
    rgba_to_rgb(c(52, 46, 39, 0.8), "blue")
  )
  expect_equal(
    rgba_to_rgb(color_rgba = c(52, 46, 39, 0.8)),
    rgba_to_rgb(c(52, 46, 39, 0.8))
  )
})

test_that("supplying both background_colour and background_color errors", {
  expect_error(
    rgba_to_rgb(
      c(52, 46, 39, 0.8),
      background_colour = "white",
      background_color = "blue"
    ),
    class = "monochromeR_error_spelling_clash"
  )
})

test_that("colour_rgba must have length 4", {
  expect_error(
    rgba_to_rgb(c(52, 46, 39)),
    class = "monochromeR_error_rgba_length"
  )
  expect_error(
    rgba_to_rgb(c(52, 46, 39, 0.5, 1)),
    class = "monochromeR_error_rgba_length"
  )
  expect_error(
    rgba_to_rgb(c("52", "46", "39", "0.5")),
    class = "monochromeR_error_rgba_length"
  )
})

test_that("rgb values in colour_rgba must be between 0 and 255", {
  expect_error(
    rgba_to_rgb(c(52, 46, 300, 0.5)),
    class = "monochromeR_error_rgb_range"
  )
  expect_error(
    rgba_to_rgb(c(-1, 46, 39, 0.5)),
    class = "monochromeR_error_rgb_range"
  )
})

test_that("alpha must be between 0 and 1", {
  for (bad_alpha in c(-0.1, 1.5, 80, NA)) {
    expect_error(
      rgba_to_rgb(c(52, 46, 39, bad_alpha)),
      class = "monochromeR_error_alpha_range"
    )
  }
  expect_no_error(rgba_to_rgb(c(52, 46, 39, 0)))
  expect_no_error(rgba_to_rgb(c(52, 46, 39, 1)))
})

test_that("invalid background colours error", {
  expect_error(
    rgba_to_rgb(c(52, 46, 39, 0.8), "foo"),
    class = "monochromeR_error_colour_name"
  )
  expect_error(
    rgba_to_rgb(c(52, 46, 39, 0.8), c(1, 2)),
    class = "monochromeR_error_colour_type"
  )
})

# rgba_to_hex ------------------------------------------------------------

# Note: grDevices::rgb(..., maxColorValue = 255) truncates rather than rounds,
# e.g. 92.6 -> 92 (0x5C)

test_that("rgba is converted to hex, blended with white by default", {
  expect_equal(rgba_to_hex(c(52, 46, 39, 0.8)), "#5C5752")
  expect_equal(rgba_to_hex(c(52, 46, 39, 1)), "#342E27")
  expect_equal(rgba_to_hex(c(52, 46, 39, 0)), "#FFFFFF")
})

test_that("background colour is respected", {
  expect_equal(rgba_to_hex(c(52, 46, 39, 0.8), "blue"), "#292452")
  expect_equal(rgba_to_hex(c(52, 46, 39, 0.8), "#0000ff"), "#292452")
  expect_equal(rgba_to_hex(c(52, 46, 39, 0.8), c(0, 0, 255)), "#292452")
})

test_that("US spelling arguments are accepted", {
  expect_equal(
    rgba_to_hex(color_rgba = c(52, 46, 39, 0.8), background_color = "blue"),
    "#292452"
  )
  expect_equal(rgba_to_hex(color_rgba = c(52, 46, 39, 0.8)), "#5C5752")
})

test_that("errors from rgba_to_rgb are propagated", {
  expect_error(
    rgba_to_hex(c(52, 46, 39)),
    class = "monochromeR_error_rgba_length"
  )
  expect_error(
    rgba_to_hex(c(52, 46, 39, 0.8), "foo"),
    class = "monochromeR_error_colour_name"
  )
})

# rgb_to_hex ------------------------------------------------------------

test_that("rgb matrices are converted to hex", {
  expect_equal(rgb_to_hex(rgba_to_rgb(c(52, 46, 39, 0.8))), "#5C5752")
  expect_equal(rgb_to_hex(grDevices::col2rgb("purple")), "#A020F0")
})

test_that("plain rgb vectors are converted to hex", {
  expect_equal(rgb_to_hex(c(255, 0, 0)), "#FF0000")
  expect_equal(rgb_to_hex(c(0, 0, 0)), "#000000")
  expect_equal(rgb_to_hex(c(15, 75, 99)), "#0F4B63")
})

test_that("non-integer values are truncated, not rounded", {
  # grDevices::rgb(..., maxColorValue = 255) coerces to integer
  expect_equal(rgb_to_hex(c(92.6, 87.8, 82.2)), "#5C5752")
  expect_equal(rgb_to_hex(c(50.9999, 0, 0)), "#320000")
})

test_that("floating point error just above 255 is accepted, as before", {
  expect_equal(rgb_to_hex(c(255 + 1e-12, 0, 0)), "#FF0000")
})

test_that("invalid rgb values error", {
  expect_error(rgb_to_hex(c(1, 2)), class = "monochromeR_error_rgb_length")
  expect_error(rgb_to_hex("red"), class = "monochromeR_error_rgb_length")
  expect_error(rgb_to_hex(c(256, 0, 0)), class = "monochromeR_error_rgb_range")
  expect_error(rgb_to_hex(c(-1, 0, 0)), class = "monochromeR_error_rgb_range")
  expect_error(rgb_to_hex(c(NA, 0, 0)), class = "monochromeR_error_rgb_range")
})

# hex_to_rgb ------------------------------------------------------------

test_that("hex codes are converted to an rgb string", {
  expect_equal(hex_to_rgb("#fafafa"), "r = 250, g = 250, b = 250")
  expect_equal(hex_to_rgb("#0F4B63"), "r = 15, g = 75, b = 99")
})

test_that("colour names are converted to an rgb string", {
  expect_equal(hex_to_rgb("purple"), "r = 160, g = 32, b = 240")
  expect_equal(hex_to_rgb("white"), "r = 255, g = 255, b = 255")
})

test_that("single unnamed input returns an unnamed string", {
  expect_null(names(hex_to_rgb("#fafafa")))
})

test_that("vectors of colours return one string per colour", {
  expect_equal(
    hex_to_rgb(c("#fafafa", "purple", "#0F4B63")),
    c(
      "r = 250, g = 250, b = 250",
      "r = 160, g = 32, b = 240",
      "r = 15, g = 75, b = 99"
    )
  )
  expect_length(
    hex_to_rgb(generate_palette("red", "go_lighter", n_colours = 5)),
    5
  )
})

test_that("names are kept", {
  expect_equal(
    hex_to_rgb(c("unripe" = "#89973d", "ripe" = "#e8b92f")),
    c(
      "unripe" = "r = 137, g = 151, b = 61",
      "ripe" = "r = 232, g = 185, b = 47"
    )
  )
})

test_that("alpha channel in hex codes is dropped", {
  expect_equal(hex_to_rgb("#0F4B6380"), "r = 15, g = 75, b = 99")
})

test_that("round trips with rgb_to_hex", {
  expect_equal(hex_to_rgb(rgb_to_hex(c(15, 75, 99))), "r = 15, g = 75, b = 99")
})

test_that("invalid colours error", {
  expect_error(hex_to_rgb("foo"), class = "monochromeR_error_colour_name")
  expect_error(
    hex_to_rgb(c("red", "foo")),
    class = "monochromeR_error_colour_name"
  )
  expect_error(
    hex_to_rgb(NA_character_),
    class = "monochromeR_error_colour_name"
  )
  expect_error(
    hex_to_rgb(c(15, 75, 99)),
    class = "monochromeR_error_colour_type"
  )
})
