# Use the device's default font in tests, so that snapshots and test results
# don't depend on which graphics device happens to be open. Karla is tested
# explicitly in test-fonts.R.
withr::local_options(
  monochromeR.font = "",
  .local_envir = testthat::teardown_env()
)
