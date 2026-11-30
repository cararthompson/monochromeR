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
  expect_error(rgba_to_hex(c(52, 46, 39)), "colour_rgba must be vector of length 4")
  expect_error(rgba_to_hex(c(52, 46, 39, 0.8), "foo"), invalid_colour_name_msg)
})
