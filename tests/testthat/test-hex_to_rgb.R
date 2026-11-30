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
    c("r = 250, g = 250, b = 250", "r = 160, g = 32, b = 240", "r = 15, g = 75, b = 99")
  )
  expect_length(hex_to_rgb(generate_palette("red", "go_lighter", n_colours = 5)), 5)
})

test_that("names are kept", {
  expect_equal(
    hex_to_rgb(c("unripe" = "#89973d", "ripe" = "#e8b92f")),
    c("unripe" = "r = 137, g = 151, b = 61", "ripe" = "r = 232, g = 185, b = 47")
  )
})

test_that("alpha channel in hex codes is dropped", {
  expect_equal(hex_to_rgb("#0F4B6380"), "r = 15, g = 75, b = 99")
})

test_that("round trips with rgb_to_hex", {
  expect_equal(hex_to_rgb(rgb_to_hex(c(15, 75, 99))), "r = 15, g = 75, b = 99")
})

test_that("invalid colours error", {
  expect_error(hex_to_rgb("foo"))
  expect_error(hex_to_rgb(c("red", "foo")))
})
