test_that("the magrittr pipe is re-exported", {
  palette <- generate_palette("red", "go_lighter", n_colours = 5)
  expect_equal(palette %>% length(), 5) # nolint: pipe_consistency_linter.
})
