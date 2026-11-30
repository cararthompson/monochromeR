test_that("the magrittr pipe is re-exported", {
  expect_equal(
    generate_palette("red", "go_lighter", n_colours = 5) %>% length(),
    5
  )
})
