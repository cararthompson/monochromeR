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
