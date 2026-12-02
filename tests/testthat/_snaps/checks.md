# the deprecation warning suggests grDevices::col2rgb()

    Code
      out <- check_colour_return_rgb("white", "test_colour")
    Condition
      Warning:
      `check_colour_return_rgb()` was deprecated in monochromeR 0.3.0.
      i Please use `grDevices::col2rgb()` instead.
      i It also now returns a named vector, `c(r = , g = , b = )`, rather than a matrix.

