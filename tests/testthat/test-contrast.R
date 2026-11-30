test_that("relative luminance matches WCAG reference values", {
  expect_equal(relative_luminance("#000000"), 0)
  expect_equal(relative_luminance("#FFFFFF"), 1)
  expect_equal(relative_luminance("#FF0000"), 0.2126)
  expect_equal(relative_luminance("#00FF00"), 0.7152)
  expect_equal(relative_luminance("#0000FF"), 0.0722)
})

test_that("relative luminance is vectorised and accepts colour names", {
  expect_equal(relative_luminance(c("black", "white", "red")), c(0, 1, 0.2126))
  expect_null(names(relative_luminance(c(a = "black", b = "white"))))
})

test_that("contrast ratios match WCAG reference values", {
  expect_equal(contrast_ratio("black", "white"), 21)
  expect_equal(contrast_ratio("white", "white"), 1)
  expect_equal(contrast_ratio("#FF0000", "white"), 1.05 / 0.2626)
  expect_equal(contrast_ratio("#FF0000", "black"), 0.2626 / 0.05)
  # Well-known pair either side of the 4.5:1 AA threshold
  expect_equal(contrast_ratio("#777777", "white"), 4.48, tolerance = 0.001)
  expect_equal(contrast_ratio("#767676", "white"), 4.54, tolerance = 0.001)
})

test_that("contrast ratio is symmetric and at least 1", {
  expect_equal(
    contrast_ratio("#89973d", "white"),
    contrast_ratio("white", "#89973d")
  )
  ratios <- contrast_ratio(
    generate_palette("steelblue", "go_both_ways", n_colours = 9),
    "black"
  )
  expect_true(all(ratios >= 1))
})

test_that("contrast ratio is vectorised over colour", {
  expect_equal(contrast_ratio(c("black", "white"), "white"), c(21, 1))
  expect_length(
    contrast_ratio(generate_palette("red", "go_lighter", n_colours = 5)),
    5
  )
})

test_that("against defaults to white", {
  expect_equal(
    contrast_ratio("#FF0000"),
    contrast_ratio("#FF0000", against = "white")
  )
  expect_equal(contrast_ratio("black"), 21)
})

test_that("colour and against accept names, hex codes and rgb vectors", {
  expected <- contrast_ratio("#0F4B63", "#000000")
  expect_equal(contrast_ratio(c(15, 75, 99), "black"), expected)
  expect_equal(contrast_ratio("#0f4b63", c(0, 0, 0)), expected)
  expect_equal(
    contrast_ratio(c("black", "#FFFFFF", "red"), "white"),
    c(21, 1, 1.05 / 0.2626)
  )
})

test_that("names are kept, and unnamed input gives unnamed output", {
  out <- contrast_ratio(c("dark" = "black", "light" = "white"))
  expect_equal(out, c("dark" = 21, "light" = 1))
  expect_null(names(contrast_ratio(c("black", "white"))))
  expect_null(names(contrast_ratio(c(15, 75, 99))))
})

test_that("US spelling is accepted", {
  expect_equal(contrast_ratio(color = "black", against = "white"), 21)
})

test_that("empty input returns an empty vector", {
  expect_equal(contrast_ratio(character(0)), numeric(0))
})

test_that("invalid colours give the package's usual errors", {
  expect_error(contrast_ratio("foo"), class = "monochromeR_error_colour_name")
  expect_error(
    contrast_ratio(c("red", "foo")),
    class = "monochromeR_error_colour_name"
  )
  expect_error(
    contrast_ratio("red", against = "foo"),
    class = "monochromeR_error_colour_name"
  )
  expect_error(
    contrast_ratio(c(-1, 0, 0)),
    class = "monochromeR_error_rgb_range"
  )
  expect_error(contrast_ratio(c(1, 2)), class = "monochromeR_error_colour_type")
  expect_error(
    contrast_ratio("red", against = c("black", "white")),
    class = "monochromeR_error_colour_type"
  )
})

test_that("contrast ratios are formatted and rounded down", {
  expect_equal(format_contrast_ratio(21), "21.0:1")
  expect_equal(
    format_contrast_ratio(contrast_ratio("black", "white")),
    "21.0:1"
  )
  expect_equal(format_contrast_ratio(1), "1.0:1")
  expect_equal(format_contrast_ratio(4.49), "4.4:1")
  expect_equal(format_contrast_ratio(3.9985), "3.9:1")
  expect_equal(format_contrast_ratio(c(5.25, 7)), c("5.2:1", "7.0:1"))
})
