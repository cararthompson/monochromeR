test_that("Karla is bundled with the package, with its licence", {
  font_dir <- system.file("fonts", "karla", package = "monochromeR")
  expect_true(file.exists(file.path(font_dir, "Karla-Regular.ttf")))
  expect_true(file.exists(file.path(font_dir, "Karla-Bold.ttf")))
  expect_true(file.exists(file.path(font_dir, "OFL.txt")))
})

test_that("Karla is available to systemfonts after loading", {
  available <- c(
    systemfonts::registry_fonts()$family,
    systemfonts::system_fonts()$family
  )
  expect_true("Karla" %in% available)
})

test_that("registering Karla again doesn't error", {
  expect_no_error(register_karla())
  expect_no_error(register_karla())
})

test_that("devices that support registered fonts are recognised", {
  expect_true(device_supports_registered_fonts("agg_png"))
  expect_true(device_supports_registered_fonts("agg_record"))
  expect_true(device_supports_registered_fonts("devSVG"))
  expect_false(device_supports_registered_fonts("pdf"))
  expect_false(device_supports_registered_fonts("postscript"))
  expect_false(device_supports_registered_fonts("quartz"))
  expect_false(device_supports_registered_fonts("windows"))
  expect_false(device_supports_registered_fonts(""))
})

test_that("RStudio's device supports Karla only with the AGG backend", {
  withr::local_options(RStudioGD.backend = "ragg")
  expect_true(device_supports_registered_fonts("RStudioGD"))
  withr::local_options(RStudioGD.backend = "default")
  expect_false(device_supports_registered_fonts("RStudioGD"))
})

test_that("current_device_name() uses the open device, or the default device", {
  with_null_device(expect_equal(current_device_name(), "pdf"))

  if (names(grDevices::dev.cur()) == "null device") {
    withr::local_options(device = "agg_png")
    expect_equal(current_device_name(), "agg_png")
    withr::local_options(device = function(...) NULL)
    expect_equal(current_device_name(), "")
  }
})

test_that("palette_font() picks Karla only for supporting devices", {
  withr::local_options(monochromeR.font = NULL)

  local_mocked_bindings(current_device_name = function() "agg_png")
  expect_equal(palette_font(), "Karla")

  local_mocked_bindings(current_device_name = function() "pdf")
  expect_equal(palette_font(), "")
})

test_that("the monochromeR.font option overrides the device check", {
  local_mocked_bindings(current_device_name = function() "pdf")
  withr::local_options(monochromeR.font = "Karla")
  expect_equal(palette_font(), "Karla")

  local_mocked_bindings(current_device_name = function() "agg_png")
  withr::local_options(monochromeR.font = "")
  expect_equal(palette_font(), "")
})

test_that("view_palette() uses the chosen font for labels and titles", {
  withr::local_options(monochromeR.font = "Karla")
  p <- view_palette(c("#464E69", "#8C90A1"), view_contrast = TRUE)
  expect_equal(p$layers[[2]]$aes_params$family, "Karla")
  expect_equal(p$layers[[3]]$aes_params$family, "Karla")
  expect_equal(p$theme$text$family, "Karla")
})

test_that("view_palette() leaves the theme font alone when using the device default", {
  withr::local_options(monochromeR.font = "")
  p <- view_palette(c("#464E69", "#8C90A1"))
  expect_equal(p$layers[[2]]$aes_params$family, "")
  expect_equal(p$theme$text$family, "")
})

test_that("Karla plots render on a supporting device", {
  skip_if_not_installed("ragg")
  withr::local_options(monochromeR.font = "Karla")
  file <- withr::local_tempfile(fileext = ".png")
  ragg::agg_png(file)
  expect_no_error(print(view_palette(
    c("#464E69", "#8C90A1"),
    view_contrast = TRUE
  )))
  grDevices::dev.off()
  expect_true(file.size(file) > 0)
})

test_that("plots created for an unsupported device render without error", {
  withr::local_options(monochromeR.font = NULL)
  expect_no_error(with_null_device(print(view_palette(c(
    "#464E69",
    "#8C90A1"
  )))))
  expect_no_error(with_null_device(
    generate_palette("red", "go_lighter", n_colours = 3, view_palette = TRUE)
  ))
})
