# Run code with a null graphics device so printed plots don't create Rplots.pdf
with_null_device <- function(code) {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  force(code)
}
