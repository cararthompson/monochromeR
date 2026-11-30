# Karla is bundled in inst/fonts/karla (SIL Open Font License 1.1) and
# registered with systemfonts when the package loads, so devices built on
# systemfonts (ragg, svglite, RStudio's AGG backend) can use it without it
# being installed on the user's system.
#
# Base devices such as pdf() and postscript() can't see registered fonts, and
# error with "invalid font type" if asked for one. So Karla is only used when
# the current (or default) device is known to support it; otherwise plots use
# the device's default font. Users can override this with
# options(monochromeR.font = "Karla") or options(monochromeR.font = "").

.onLoad <- function(libname, pkgname) {
  register_karla()
}

register_karla <- function() {
  font_dir <- system.file("fonts", "karla", package = "monochromeR")
  # register_font() errors if Karla is already installed on the system or
  # already registered, in which case it's available anyway
  tryCatch(
    systemfonts::register_font(
      name = "Karla",
      plain = file.path(font_dir, "Karla-Regular.ttf"),
      bold = file.path(font_dir, "Karla-Bold.ttf")
    ),
    error = function(e) NULL
  )
  invisible()
}

# The font family to use in plots: "Karla" where the device supports it,
# otherwise "" (the device default)
palette_font <- function() {
  user_font <- getOption("monochromeR.font")
  if (!is.null(user_font)) {
    return(user_font)
  }
  if (device_supports_registered_fonts(current_device_name())) "Karla" else ""
}

# Name of the open device, or of the device that will open when a plot is drawn
current_device_name <- function() {
  device <- names(grDevices::dev.cur())
  if (device == "null device") {
    default_device <- getOption("device")
    device <- if (is.character(default_device)) default_device else ""
  }
  device
}

device_supports_registered_fonts <- function(device) {
  if (identical(device, "RStudioGD")) {
    return(identical(getOption("RStudioGD.backend"), "ragg"))
  }
  grepl("^agg_|svg", device, ignore.case = TRUE)
}
