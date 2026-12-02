# Classes ---------------------------------------------------------------------

test_that("conditions carry a specific class and a package-wide class", {
  err <- rlang::catch_cnd(monochromeR_stop("Oops", class = "test"))
  expect_s3_class(err, c("monochromeR_error_test", "monochromeR_error"))
  expect_s3_class(err, "rlang_error")

  wrn <- rlang::catch_cnd(monochromeR_warn("Careful", class = "test"))
  expect_s3_class(wrn, c("monochromeR_warning_test", "monochromeR_warning"))

  msg <- rlang::catch_cnd(monochromeR_inform("FYI", class = "test"))
  expect_s3_class(msg, c("monochromeR_message_test", "monochromeR_message"))
})

test_that("messages are interpolated in the caller's environment", {
  f <- function() {
    value <- "#123456"
    monochromeR_stop("Got {value}", class = "test")
  }
  expect_error(f(), "Got #123456", class = "monochromeR_error_test")
})

test_that("errors name the user-facing function, not internal helpers", {
  err <- rlang::catch_cnd(generate_palette("foo", "go_darker"))
  expect_identical(err$call[[1]], quote(generate_palette))

  err <- rlang::catch_cnd(contrast_ratio(c("red", "foo")))
  expect_identical(err$call[[1]], quote(contrast_ratio))

  err <- rlang::catch_cnd(rgba_to_hex(c(52, 46, 39, 0.8), "foo"))
  expect_identical(err$call[[1]], quote(rgba_to_rgb))
})

# Wording ---------------------------------------------------------------------
# These snapshots record the full text of every message, so changes to the
# wording show up in review (see _snaps/conditions.md).

test_that("colour errors are worded helpfully", {
  expect_snapshot(error = TRUE, generate_palette("foo", "go_darker"))
  expect_snapshot(error = TRUE, generate_palette(c(-5, 0, 300), "go_darker"))
  expect_snapshot(error = TRUE, generate_palette(c(NA, 0, 0), "go_darker"))
  expect_snapshot(error = TRUE, generate_palette(c(1, 2), "go_darker"))
  expect_snapshot(error = TRUE, contrast_ratio("red", against = "foo"))
})

test_that("rgba errors are worded helpfully", {
  expect_snapshot(error = TRUE, rgba_to_rgb(c(52, 46, 39)))
  expect_snapshot(error = TRUE, rgba_to_hex(c(52, 46, 39, 0.8), c(1, 2)))
  expect_snapshot(error = TRUE, rgba_to_rgb(c(52, 46, 39, 1.5)))
  expect_snapshot(error = TRUE, rgb_to_hex(c(1, 2)))
  expect_snapshot(error = TRUE, hex_to_rgb(c(15, 75, 99)))
})

test_that("modification errors are worded helpfully", {
  expect_snapshot(error = TRUE, generate_palette("red", "go_sideways"))
  expect_snapshot(error = TRUE, generate_palette("red", "go_lighte"))
  expect_snapshot(error = TRUE, generate_palette("red"))
  expect_snapshot(error = TRUE, generate_palette("red", "blend"))
  expect_snapshot(
    error = TRUE,
    generate_palette("red", "green", blend_colour = "blue")
  )
})

test_that("validation errors are worded helpfully", {
  expect_snapshot(error = TRUE, generate_palette("red", "go_darker", 2.5))
  expect_snapshot(error = TRUE, generate_palette("red", "go_darker", "5"))
  expect_snapshot(
    error = TRUE,
    generate_palette("red", "go_darker", view_palette = "yes")
  )
  expect_snapshot(error = TRUE, view_palette(c(15, 75, 99)))
  expect_snapshot(
    error = TRUE,
    view_palette("red", contrast_colours = c("black", "white", "red"))
  )
})

test_that("unused argument messages are worded helpfully", {
  expect_snapshot(generate_palette("red", "go_darker", view_labels = FALSE))
  expect_snapshot(
    generate_palette(
      "red",
      "go_darker",
      view_labels = FALSE,
      view_contrast = FALSE
    )
  )
  expect_snapshot(
    p <- view_palette("red", view_labels = FALSE, view_contrast = FALSE)
  )
  expect_snapshot(
    p <- view_palette(
      "red",
      view_labels = FALSE,
      view_contrast = FALSE,
      contrast_colours = "navy"
    )
  )
})

test_that("argument errors are worded helpfully", {
  expect_snapshot(
    error = TRUE,
    generate_palette("red", "go_darker", n_colurs = 5)
  )
  expect_snapshot(
    error = TRUE,
    generate_palette("red", "go_darker", n_colurs = 5, palette_size = 2)
  )
  expect_snapshot(
    error = TRUE,
    generate_palette(
      "red",
      "go_darker",
      3,
      NULL,
      FALSE,
      TRUE,
      TRUE,
      "navy",
      "extra"
    )
  )
  expect_snapshot(
    error = TRUE,
    generate_palette("red", "go_darker", color = "blue")
  )
})

test_that("the blend message is worded helpfully", {
  expect_snapshot(generate_palette("red", "go_darker", blend_colour = "blue"))
})

test_that("no-room warnings are worded helpfully", {
  expect_snapshot(generate_palette("white", "go_lighter"))
  expect_snapshot(generate_palette("black", "go_darker"))
  expect_snapshot(generate_palette("white", "go_both_ways"))
  expect_snapshot(generate_palette("black", "go_both_ways"))
  expect_snapshot(
    suppressMessages(generate_palette("red", blend_colour = "#FF0000"))
  )
  expect_snapshot(generate_palette("red", "#FF0000"))
})
