# A small function with the same shape as the package's exported functions
f <- function(colour, n_colours = 3, ...) {
  apply_us_spellings(list(...), c(color = "colour", n_colors = "n_colours"))
  list(colour = colour, n_colours = n_colours)
}

test_that("US spellings are assigned to the UK-spelled arguments", {
  expect_equal(f(color = "red"), list(colour = "red", n_colours = 3))
  expect_equal(f("red", n_colors = 5), list(colour = "red", n_colours = 5))
  expect_equal(
    f(color = "red", n_colors = 5),
    list(colour = "red", n_colours = 5)
  )
})

test_that("UK spellings work as normal", {
  expect_equal(f("red"), list(colour = "red", n_colours = 3))
  expect_equal(f("red", n_colours = 5), list(colour = "red", n_colours = 5))
})

test_that("supplying both spellings errors", {
  expect_error(
    f("red", color = "blue"),
    class = "monochromeR_error_spelling_clash"
  )
  expect_error(
    f("red", n_colours = 5, n_colors = 5),
    class = "monochromeR_error_spelling_clash"
  )
})

test_that("unknown arguments error", {
  expect_error(
    f("red", n_colurs = 5),
    class = "monochromeR_error_unknown_argument"
  )
  expect_error(
    f("red", 5, "extra"),
    class = "monochromeR_error_unknown_argument"
  )
})

test_that("typos get a suggestion, unrelated names don't", {
  expect_equal(
    suggest_arguments("n_colour", c("colour", "n_colours", "color")),
    c(i = "Did you mean `n_colours` instead of `n_colour`?")
  )
  expect_equal(
    suggest_arguments("colors", c("colour", "n_colours", "color")),
    c(i = "Did you mean `color` instead of `colors`?")
  )
  expect_equal(
    suggest_arguments("palette_size", c("colour", "n_colours")),
    character()
  )
})

test_that("suggestions are escaped for cli", {
  expect_equal(
    suggest_arguments("{x}", "{x}y"),
    c(i = "Did you mean `{{x}}y` instead of `{{x}}`?")
  )
})

test_that("shortened argument names still work, through R's partial matching", {
  # Arguments before `...` can be partially matched, so this is n_colours
  expect_length(generate_palette("red", "go_darker", n_colour = 5), 5)
})

test_that("exported functions reject unknown arguments", {
  expect_error(
    generate_palette("red", "go_darker", n_colurs = 5),
    class = "monochromeR_error_unknown_argument"
  )
  expect_error(
    contrast_ratio("red", agianst = "black"),
    class = "monochromeR_error_unknown_argument"
  )
  expect_error(
    rgba_to_rgb(c(1, 2, 3, 0.5), background = "blue", alpha = 1),
    class = "monochromeR_error_unknown_argument"
  )
  expect_error(
    rgba_to_hex(c(1, 2, 3, 0.5), bg_colour = "blue"),
    class = "monochromeR_error_unknown_argument"
  )
})

test_that("generate_palette() rejects clashing spellings", {
  expect_error(
    generate_palette("red", "go_darker", color = "blue"),
    class = "monochromeR_error_spelling_clash"
  )
})
