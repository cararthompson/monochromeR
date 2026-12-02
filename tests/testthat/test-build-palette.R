# The previous implementation: one rgba_to_hex() call per alpha
old_blend <- function(col_rgb, alphas, background) {
  vapply(
    alphas,
    function(alpha) rgba_to_hex(c(col_rgb, alpha), background),
    character(1)
  )
}

# palette_alphas() ------------------------------------------------------------

test_that("palette_alphas() runs evenly from 1 to 0.2", {
  expect_equal(palette_alphas(5), c(1, 0.8, 0.6, 0.4, 0.2))
  expect_identical(palette_alphas(1), 1)
  expect_identical(palette_alphas(7), seq(1, 0.2, length.out = 7))
})

# both_ways_alphas() ----------------------------------------------------------

test_that("both_ways_alphas() keeps the starting colour for odd n", {
  alphas <- both_ways_alphas(5)
  all_alphas <- palette_alphas(5)
  expect_identical(alphas$lighter, all_alphas[c(5, 3, 1)])
  expect_identical(alphas$darker, all_alphas[c(3, 5)])
})

test_that("both_ways_alphas() splits the starting colour for even n", {
  alphas <- both_ways_alphas(4)
  all_alphas <- palette_alphas(4)
  expect_identical(alphas$lighter, rev(all_alphas[c(2, 4)]))
  expect_identical(alphas$darker, all_alphas[c(2, 4)])
})

test_that("both_ways_alphas() gives n_colours alphas in total", {
  for (n in 1:12) {
    alphas <- both_ways_alphas(n)
    expect_length(c(alphas$lighter, alphas$darker), n)
  }
})

test_that("a single both-ways colour is the starting colour", {
  expect_identical(both_ways_alphas(1), list(lighter = 1, darker = numeric(0)))
})

# blend_colours() -------------------------------------------------------------

test_that("blend_colours() is identical to the previous rgba_to_hex() loop", {
  colours <- list(
    c(r = 255, g = 0, b = 0),
    c(r = 15, g = 75, b = 99),
    c(r = 255, g = 255, b = 255),
    c(r = 0, g = 0, b = 0),
    c(r = 137, g = 151, b = 61),
    c(r = 70, g = 130, b = 180)
  )
  backgrounds <- list(white_rgb, black_rgb, c(r = 0, g = 0, b = 255))
  for (col_rgb in colours) {
    for (background in backgrounds) {
      for (n in c(1, 2, 3, 5, 8, 12, 25)) {
        alphas <- palette_alphas(n)
        expect_identical(
          blend_colours(col_rgb, alphas, background),
          old_blend(col_rgb, alphas, background)
        )
      }
    }
  }
})

test_that("blend_colours() handles no alphas", {
  expect_identical(
    blend_colours(c(r = 1, g = 2, b = 3), numeric(0), white_rgb),
    character(0)
  )
})

test_that("blend_colours() returns unnamed hex codes", {
  out <- blend_colours(c(r = 255, g = 0, b = 0), c(1, 0.5), white_rgb)
  expect_null(names(out))
  expect_identical(out, c("#FF0000", "#FF7F7F"))
})

# build_palette() -------------------------------------------------------------

test_that("build_palette() covers each modification", {
  red <- c(r = 255, g = 0, b = 0)
  expect_identical(
    build_palette(red, "go_lighter", 5),
    c("#FF0000", "#FF3232", "#FF6666", "#FF9999", "#FFCCCC")
  )
  expect_identical(
    build_palette(red, "go_darker", 5),
    c("#FF0000", "#CC0000", "#990000", "#650000", "#330000")
  )
  expect_identical(
    build_palette(red, "go_both_ways", 5),
    c("#FFCCCC", "#FF6666", "#FF0000", "#990000", "#330000")
  )
  expect_identical(
    build_palette(red, "blend", 3, blend_rgb = c(r = 0, g = 0, b = 255)),
    c("#FF0000", "#990066", "#3300CC")
  )
})

# no_room_reason() ------------------------------------------------------------

test_that("no_room_reason() spots palettes with identical colours", {
  white <- white_rgb
  black <- black_rgb
  red <- c(r = 255, g = 0, b = 0)
  expect_identical(no_room_reason(white, "go_lighter", 3), "lighter_than_white")
  expect_identical(no_room_reason(black, "go_darker", 3), "darker_than_black")
  expect_identical(no_room_reason(white, "go_both_ways", 3), "lighter_half")
  expect_identical(no_room_reason(black, "go_both_ways", 3), "darker_half")
  expect_identical(no_room_reason(red, "blend", 3, red), "same_colour")
})

test_that("no_room_reason() is NULL when there's room", {
  red <- c(r = 255, g = 0, b = 0)
  expect_null(no_room_reason(white_rgb, "go_darker", 3))
  expect_null(no_room_reason(black_rgb, "go_lighter", 3))
  expect_null(no_room_reason(red, "go_both_ways", 3))
  expect_null(no_room_reason(red, "blend", 3, black_rgb))
  expect_null(no_room_reason(white_rgb, "go_lighter", 1))
})

test_that("every no_room_reason() has a message", {
  reasons <- c(
    "lighter_than_white",
    "darker_than_black",
    "lighter_half",
    "darker_half",
    "same_colour"
  )
  for (reason in reasons) {
    expect_type(no_room_message(reason), "character")
  }
})
