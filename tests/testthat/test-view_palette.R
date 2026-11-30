unnamed_palette <- c("#464E69", "#8C90A1", "#D1D2D9")
named_palette <- c(
  "unripe" = "#89973d",
  "ripe" = "#e8b92f",
  "overripe" = "#a45e41"
)

test_that("returns a ggplot", {
  expect_s3_class(view_palette(unnamed_palette), "ggplot")
  expect_s3_class(view_palette(unnamed_palette, view_labels = FALSE), "ggplot")
})

test_that("labels add two text layers on top of the tiles", {
  with_labels <- view_palette(unnamed_palette)
  without_labels <- view_palette(unnamed_palette, view_labels = FALSE)

  expect_length(with_labels$layers, 3)
  expect_length(without_labels$layers, 1)
  expect_s3_class(with_labels$layers[[1]]$geom, "GeomTile")
  expect_s3_class(with_labels$layers[[2]]$geom, "GeomText")
  expect_s3_class(with_labels$layers[[3]]$geom, "GeomText")
})

test_that("tiles are filled with the palette colours in order", {
  built <- ggplot2::ggplot_build(view_palette(
    unnamed_palette,
    view_labels = FALSE
  ))
  tiles <- built$data[[1]]
  expect_equal(tiles$fill, unnamed_palette)
  expect_equal(tiles$x, 1:3)
})

test_that("unnamed palettes are labelled with hex codes", {
  built <- ggplot2::ggplot_build(view_palette(
    unnamed_palette,
    view_contrast = FALSE
  ))
  expect_equal(built$data[[2]]$label, unnamed_palette)
  expect_equal(built$data[[3]]$label, unnamed_palette)
})

test_that("named palettes are labelled with names and hex codes", {
  built <- ggplot2::ggplot_build(view_palette(
    named_palette,
    view_contrast = FALSE
  ))
  expected <- c(
    "\"unripe\"\n#89973d",
    "\"ripe\"\n#e8b92f",
    "\"overripe\"\n#a45e41"
  )
  expect_equal(unname(built$data[[2]]$label), expected)
  expect_equal(unname(built$data[[3]]$label), expected)
})

test_that("view_contrast adds contrast with black/white text to the matching label", {
  built <- ggplot2::ggplot_build(view_palette(
    c("#FF0000", "#FFFFFF"),
    view_contrast = TRUE
  ))
  # Layer 2 is the black text, layer 3 the white text
  expect_equal(
    built$data[[2]]$label,
    c("#FF0000\nvs black\n5.2:1", "#FFFFFF\nvs black\n21.0:1")
  )
  expect_equal(
    built$data[[3]]$label,
    c("#FF0000\nvs white\n3.9:1", "#FFFFFF\nvs white\n1.0:1")
  )
})

test_that("view_contrast works with named palettes", {
  built <- ggplot2::ggplot_build(view_palette(
    c("bright" = "#FF0000"),
    view_contrast = TRUE
  ))
  expect_equal(
    unname(built$data[[2]]$label),
    "\"bright\"\n#FF0000\nvs black\n5.2:1"
  )
  expect_equal(
    unname(built$data[[3]]$label),
    "\"bright\"\n#FF0000\nvs white\n3.9:1"
  )
})

test_that("view_contrast adds a title explaining what to aim for", {
  p <- view_palette(unnamed_palette, view_contrast = TRUE)
  expect_equal(p$labels$title, "Contrast check")
  expect_match(
    p$labels$subtitle,
    "For text, aim for a contrast over 7:1",
    fixed = TRUE
  )
  expect_match(
    p$labels$subtitle,
    "For shapes, aim for a contrast over 3:1",
    fixed = TRUE
  )
  expect_match(p$labels$subtitle, "consider adding an outline to the shape")
})

test_that("view_contrast has no effect without labels, with a message", {
  expect_message(
    p <- view_palette(unnamed_palette, view_labels = FALSE, view_contrast = TRUE),
    class = "monochromeR_message_unused_argument"
  )
  expect_no_message(view_palette(unnamed_palette, view_labels = FALSE))
  expect_length(p$layers, 1)
  expect_null(p$labels$title)
  expect_null(p$labels$subtitle)
})

test_that("invalid palettes error", {
  expect_error(
    view_palette(c(15, 75, 99)),
    class = "monochromeR_error_palette"
  )
  expect_error(view_palette(character(0)), class = "monochromeR_error_palette")
  expect_error(view_palette(NULL), class = "monochromeR_error_palette")
  expect_error(
    view_palette(c("red", "foo")),
    class = "monochromeR_error_colour_name"
  )
  expect_error(
    view_palette(c("red", NA)),
    class = "monochromeR_error_colour_name"
  )
})

test_that("logical arguments must be TRUE or FALSE", {
  expect_error(
    view_palette(unnamed_palette, view_labels = "no"),
    class = "monochromeR_error_not_flag"
  )
  expect_error(
    view_palette(unnamed_palette, view_contrast = NULL),
    class = "monochromeR_error_not_flag"
  )
})

test_that("colour names are accepted in palettes", {
  expect_s3_class(view_palette(c("red", "#00FF00")), "ggplot")
})

test_that("contrast is shown by default", {
  p <- view_palette(unnamed_palette)
  built <- ggplot2::ggplot_build(p)
  expect_true(all(grepl("vs black\n[0-9.]+:1$", built$data[[2]]$label)))
  expect_true(all(grepl("vs white\n[0-9.]+:1$", built$data[[3]]$label)))
  expect_equal(p$labels$title, "Contrast check")
})

test_that("view_contrast = FALSE hides the contrast ratios and title", {
  p <- view_palette(unnamed_palette, view_contrast = FALSE)
  built <- ggplot2::ggplot_build(p)
  expect_false(any(grepl(":1", built$data[[2]]$label)))
  expect_null(p$labels$title)
  expect_null(p$labels$subtitle)
})

test_that("accepts a generate_palette() call", {
  expect_s3_class(
    view_palette(generate_palette("pink", "go_darker", n_colours = 3)),
    "ggplot"
  )
})

test_that("palettes render as expected", {
  skip_if_not_installed("vdiffr")
  vdiffr::expect_doppelganger(
    "unnamed with labels",
    view_palette(unnamed_palette, view_contrast = FALSE)
  )
  vdiffr::expect_doppelganger(
    "unnamed without labels",
    view_palette(unnamed_palette, view_labels = FALSE)
  )
  vdiffr::expect_doppelganger(
    "named with labels",
    view_palette(named_palette, view_contrast = FALSE)
  )
  vdiffr::expect_doppelganger(
    "named without labels",
    view_palette(named_palette, view_labels = FALSE)
  )
  vdiffr::expect_doppelganger(
    "single colour",
    view_palette("#89973d", view_contrast = FALSE)
  )
  vdiffr::expect_doppelganger(
    "generated palette",
    view_palette(
      generate_palette("pink", "go_darker", n_colours = 3),
      view_contrast = FALSE
    )
  )
})

test_that("palettes with contrast ratios render as expected", {
  skip_if_not_installed("vdiffr")
  vdiffr::expect_doppelganger(
    "unnamed with contrast",
    view_palette(unnamed_palette, view_contrast = TRUE)
  )
  vdiffr::expect_doppelganger(
    "named with contrast",
    view_palette(named_palette, view_contrast = TRUE)
  )
  vdiffr::expect_doppelganger(
    "generated palette with contrast",
    view_palette(
      generate_palette("steelblue", "go_both_ways", n_colours = 7),
      view_contrast = TRUE
    )
  )
})
