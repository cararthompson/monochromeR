# Exported (deprecated) -------------------------------------------------------

test_that("check_colour_return_rgb() is deprecated", {
  lifecycle::expect_deprecated(check_colour_return_rgb("white", "test_colour"))
  lifecycle::expect_deprecated(check_colour_return_rgb(
    c(15, 75, 99),
    "test_colour"
  ))
})

test_that("the deprecation warning suggests grDevices::col2rgb()", {
  withr::local_options(lifecycle_verbosity = "warning")
  expect_snapshot(out <- check_colour_return_rgb("white", "test_colour"))
})

test_that("check_colour_return_rgb() returns a named rgb vector", {
  withr::local_options(lifecycle_verbosity = "quiet")
  expect_identical(
    check_colour_return_rgb("White", "x"),
    c(r = 255, g = 255, b = 255)
  )
  expect_identical(
    check_colour_return_rgb(c(15, 75, 99), "x"),
    c(r = 15, g = 75, b = 99)
  )
})

test_that("as.matrix() gives users a one-column matrix", {
  withr::local_options(lifecycle_verbosity = "quiet")
  out <- as.matrix(check_colour_return_rgb("white", "x"))
  expect_equal(dim(out), c(3L, 1L))
  expect_equal(as.vector(out), c(255, 255, 255))
})

test_that("check_colour_return_rgb() still errors helpfully", {
  withr::local_options(lifecycle_verbosity = "quiet")
  expect_error(
    check_colour_return_rgb("foo", "test_colour"),
    class = "monochromeR_error_colour_name"
  )
  expect_error(
    check_colour_return_rgb(c(-5, 0, 0), "my_col"),
    class = "monochromeR_error_rgb_range"
  )
})

test_that("internal functions don't trigger the deprecation warning", {
  withr::local_options(lifecycle_verbosity = "warning")
  expect_no_warning(generate_palette("red", "go_lighter", n_colours = 3))
  expect_no_warning(rgba_to_hex(c(52, 46, 39, 0.8), "blue"))
})

# Internal colour_to_rgb() ----------------------------------------------------

test_that("colour names are converted to a named rgb vector", {
  expect_identical(colour_to_rgb("white", "x"), c(r = 255, g = 255, b = 255))
  expect_identical(colour_to_rgb("White", "x"), colour_to_rgb("white", "x"))
})

test_that("hex codes are converted to a named rgb vector", {
  expect_identical(colour_to_rgb("#ffffff", "x"), c(r = 255, g = 255, b = 255))
  expect_identical(colour_to_rgb("#0F4B63", "x"), c(r = 15, g = 75, b = 99))
  expect_identical(colour_to_rgb("#0f4b63", "x"), c(r = 15, g = 75, b = 99))
})

test_that("numeric rgb vectors are returned as named doubles", {
  expect_identical(colour_to_rgb(c(15, 75, 99), "x"), c(r = 15, g = 75, b = 99))
  expect_identical(
    colour_to_rgb(c(0L, 0L, 255L), "x"),
    c(r = 0, g = 0, b = 255)
  )
  expect_identical(
    colour_to_rgb(c(red = 1, green = 2, blue = 3), "x"),
    c(r = 1, g = 2, b = 3)
  )
})

test_that("NA is not read as a colour", {
  # col2rgb(NA) would otherwise give transparent white
  expect_error(
    colour_to_rgb(NA_character_, "x"),
    class = "monochromeR_error_colour_name"
  )
  expect_false(is_colour_string(NA_character_))
})

test_that("is_colour_string() and looks_like_colour() recognise colours", {
  expect_true(is_colour_string("red"))
  expect_true(is_colour_string("#FF0000"))
  expect_false(is_colour_string("go_darker"))
  expect_false(is_colour_string(c("red", "blue")))
  expect_false(is_colour_string(1))
  expect_true(looks_like_colour("red"))
  expect_true(looks_like_colour(c(0, 0, 300)))
  expect_false(looks_like_colour(c(0, 0)))
  expect_false(looks_like_colour(NULL))
})

test_that("check_flag() and check_n_colours() name the argument", {
  my_flag <- "yes"
  err <- rlang::catch_cnd(check_flag(my_flag))
  expect_s3_class(err, "monochromeR_error_not_flag")
  expect_match(conditionMessage(err), "my_flag")
  expect_no_error(check_flag(TRUE))
  expect_no_error(check_n_colours(7))
})

test_that("unrecognised colour strings error", {
  expect_error(
    colour_to_rgb("foo", "test_colour"),
    class = "monochromeR_error_colour_name"
  )
  expect_error(
    colour_to_rgb("#zzzzzz", "test_colour"),
    class = "monochromeR_error_colour_name"
  )
  expect_error(
    colour_to_rgb("foo", "test_colour"),
    class = "monochromeR_error_colour_name"
  )
})

test_that("invalid colour strings error the same way whatever the locale", {
  for (lang in c("en", "en_GB", "fr")) {
    withr::with_envvar(
      c(LANGUAGE = lang),
      expect_error(
        colour_to_rgb("foo", "test_colour"),
        class = "monochromeR_error_colour_name"
      )
    )
  }
})

test_that("more than one colour string errors", {
  expect_error(
    colour_to_rgb(c("red", "blue"), "my_col"),
    class = "monochromeR_error_colour_type"
  )
})

test_that("numeric input of the wrong length errors and names the variable", {
  expect_error(
    colour_to_rgb(c(1, 2), "my_col"),
    class = "monochromeR_error_colour_type"
  )
  expect_error(
    colour_to_rgb(c(1, 2, 3, 4), "my_col"),
    class = "monochromeR_error_colour_type"
  )
})

test_that("rgb values outside 0-255 give a helpful error", {
  expect_error(
    colour_to_rgb(c(1, 2, 256), "my_col"),
    class = "monochromeR_error_rgb_range"
  )
  expect_error(
    colour_to_rgb(c(-5, 0, 0), "my_col"),
    class = "monochromeR_error_rgb_range"
  )
  expect_error(
    colour_to_rgb(c(-5, 0, 0), "my_col"),
    class = "monochromeR_error_rgb_range"
  )
  expect_error(
    colour_to_rgb(c(NA, 0, 0), "my_col"),
    class = "monochromeR_error_rgb_range"
  )
})

test_that("boundary rgb values are accepted", {
  expect_identical(colour_to_rgb(c(0, 0, 0), "x"), c(r = 0, g = 0, b = 0))
  expect_identical(
    colour_to_rgb(c(0, 128.5, 255), "x"),
    c(r = 0, g = 128.5, b = 255)
  )
})

test_that("non-character, non-numeric input errors", {
  expect_error(
    colour_to_rgb(TRUE, "my_col"),
    class = "monochromeR_error_colour_type"
  )
  expect_error(
    colour_to_rgb(NULL, "my_col"),
    class = "monochromeR_error_colour_type"
  )
  expect_error(
    colour_to_rgb(matrix(c(1, 2, 3), nrow = 3), "my_col"),
    class = "monochromeR_error_colour_type"
  )
})
