# Error shown when a colour string can't be interpreted
invalid_colour_name_msg <- "neither a hex colour code"

# Run code with a null graphics device so printed plots don't create Rplots.pdf
with_null_device <- function(code) {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  force(code)
}
