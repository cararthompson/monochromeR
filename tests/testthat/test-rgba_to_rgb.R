expected_rgb <- function(r, g, b) {
  matrix(c(r, g, b),
    nrow = 3, ncol = 1,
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

test_that("background_color overrides background_colour", {
  expect_equal(
    rgba_to_rgb(c(52, 46, 39, 0.8),
      background_colour = "white",
      background_color = "blue"
    ),
    rgba_to_rgb(c(52, 46, 39, 0.8), "blue")
  )
})

test_that("colour_rgba must have length 4", {
  expect_error(rgba_to_rgb(c(52, 46, 39)), "colour_rgba must be vector of length 4")
  expect_error(rgba_to_rgb(c(52, 46, 39, 0.5, 1)), "colour_rgba must be vector of length 4")
})

test_that("invalid background colours error", {
  expect_error(rgba_to_rgb(c(52, 46, 39, 0.8), "foo"), invalid_colour_name_msg)
  expect_error(rgba_to_rgb(c(52, 46, 39, 0.8), c(1, 2)), "background_colour must either be")
})
