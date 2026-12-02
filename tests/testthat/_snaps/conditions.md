# colour errors are worded helpfully

    Code
      generate_palette("foo", "go_darker")
    Condition
      Error in `generate_palette()`:
      ! The string you provided for `colour` is neither a hex colour code (e.g. "#ffffff") nor a recognised colour name (e.g. "white").
      x You supplied "foo".

---

    Code
      generate_palette(c(-5, 0, 300), "go_darker")
    Condition
      Error in `generate_palette()`:
      ! The values you provided for `colour` (-5, 0, 300) are not all between 0 and 255.
      i RGB values must be between 0 and 255 (e.g. `c(15, 75, 99)`).

---

    Code
      generate_palette(c(NA, 0, 0), "go_darker")
    Condition
      Error in `generate_palette()`:
      ! The values you provided for `colour` (NA, 0, 0) are not all between 0 and 255.
      i RGB values must be between 0 and 255 (e.g. `c(15, 75, 99)`).

---

    Code
      generate_palette(c(1, 2), "go_darker")
    Condition
      Error in `generate_palette()`:
      ! `colour` must either be a recognised colour name (e.g. "white"), a hex colour code (e.g. "#ffffff") or vector of length 3 (red value, green value, blue value), with all values between 0 and 255.

---

    Code
      contrast_ratio("red", against = "foo")
    Condition
      Error in `contrast_ratio()`:
      ! The string you provided for `against` is neither a hex colour code (e.g. "#ffffff") nor a recognised colour name (e.g. "white").
      x You supplied "foo".

# rgba errors are worded helpfully

    Code
      rgba_to_rgb(c(52, 46, 39))
    Condition
      Error in `rgba_to_rgb()`:
      ! `colour_rgba` must be vector of length 4: `c(red value, green value, blue value, alpha)`.
      i All colour values must be between 0 and 255.
      i Alpha must be between 0 and 1.

---

    Code
      rgba_to_hex(c(52, 46, 39, 0.8), c(1, 2))
    Condition
      Error in `rgba_to_rgb()`:
      ! `background_colour` must either be a recognised colour name (e.g. "white"), a hex colour code (e.g. "#ffffff") or vector of length 3 (red value, green value, blue value), with all values between 0 and 255.

---

    Code
      rgba_to_rgb(c(52, 46, 39, 1.5))
    Condition
      Error in `rgba_to_rgb()`:
      ! The alpha value you provided in `colour_rgba` (1.5) is not between 0 and 1.
      i Alpha must be between 0 (transparent) and 1 (opaque), e.g. `c(52, 46, 39, 0.8)`.

---

    Code
      rgb_to_hex(c(1, 2))
    Condition
      Error in `rgb_to_hex()`:
      ! `x` must be red, green and blue values between 0 and 255 (e.g. `c(15, 75, 99)`).

---

    Code
      hex_to_rgb(c(15, 75, 99))
    Condition
      Error in `hex_to_rgb()`:
      ! `x` must be hex colour codes (e.g. "#ffffff") and/or recognised colour names (e.g. "white").

# modification errors are worded helpfully

    Code
      generate_palette("red", "go_sideways")
    Condition
      Error in `generate_palette()`:
      ! `modification` must be one of the following: "go_darker", "go_lighter", "go_both_ways", or a colour to blend towards (e.g. "blue").
      x You supplied "go_sideways".

---

    Code
      generate_palette("red", "go_lighte")
    Condition
      Error in `generate_palette()`:
      ! `modification` must be one of the following: "go_darker", "go_lighter", "go_both_ways", or a colour to blend towards (e.g. "blue").
      x You supplied "go_lighte".
      i Did you mean "go_lighter"?

---

    Code
      generate_palette("red")
    Condition
      Error in `generate_palette()`:
      ! Please tell me which way to take the palette with `modification`.
      i Use "go_darker", "go_lighter" or "go_both_ways", or a colour to blend towards (e.g. `generate_palette("red", "blue")`).

---

    Code
      generate_palette("red", "blend")
    Condition
      Error in `generate_palette()`:
      ! To use `modification = "blend"`, please also supply a `blend_colour`.
      i Or give the colour to blend towards as `modification`, e.g. `generate_palette("red", "blue")`.

---

    Code
      generate_palette("red", "green", blend_colour = "blue")
    Condition
      Error in `generate_palette()`:
      ! You supplied two colours to blend towards: `modification` and `blend_colour`.
      i Please supply just one, e.g. `generate_palette("red", "blue")`.

# validation errors are worded helpfully

    Code
      generate_palette("red", "go_darker", 2.5)
    Condition
      Error in `generate_palette()`:
      ! `n_colours` must be a whole number of 1 or more (e.g. 5).
      x You supplied 2.5.

---

    Code
      generate_palette("red", "go_darker", "5")
    Condition
      Error in `generate_palette()`:
      ! `n_colours` must be a whole number of 1 or more (e.g. 5).
      x You supplied "5".

---

    Code
      generate_palette("red", "go_darker", view_palette = "yes")
    Condition
      Error in `generate_palette()`:
      ! `view_palette` must be either TRUE or FALSE.
      x You supplied "yes".

---

    Code
      view_palette(c(15, 75, 99))
    Condition
      Error in `view_palette()`:
      ! `monochrome_palette` must be a vector of hex colour codes and/or colour names, such as the output of `generate_palette()`.
      x You supplied a double vector.

---

    Code
      view_palette("red", contrast_colours = c("black", "white", "red"))
    Condition
      Error in `view_palette()`:
      ! `contrast_colours` must be one or two colour names and/or hex colour codes (e.g. `c("black", "#F5F0E6")`).
      x You supplied a character vector.

# unused argument messages are worded helpfully

    Code
      generate_palette("red", "go_darker", view_labels = FALSE)
    Message
      `view_labels` only has an effect when `view_palette = TRUE`.
    Output
      [1] "#FF0000" "#990000" "#330000"

---

    Code
      generate_palette("red", "go_darker", view_labels = FALSE, view_contrast = FALSE)
    Message
      `view_labels` and `view_contrast` only have an effect when `view_palette = TRUE`.
    Output
      [1] "#FF0000" "#990000" "#330000"

---

    Code
      p <- view_palette("red", view_labels = FALSE, view_contrast = FALSE)
    Message
      `view_contrast` only has an effect when `view_labels = TRUE`.

---

    Code
      p <- view_palette("red", view_labels = FALSE, view_contrast = FALSE,
        contrast_colours = "navy")
    Message
      `view_contrast` and `contrast_colours` only have an effect when `view_labels = TRUE`.

# argument errors are worded helpfully

    Code
      generate_palette("red", "go_darker", n_colurs = 5)
    Condition
      Error in `generate_palette()`:
      ! There is no argument called `n_colurs`.
      i Did you mean `n_colours` instead of `n_colurs`?

---

    Code
      generate_palette("red", "go_darker", n_colurs = 5, palette_size = 2)
    Condition
      Error in `generate_palette()`:
      ! There are no arguments called `n_colurs` and `palette_size`.
      i Did you mean `n_colours` instead of `n_colurs`?

---

    Code
      generate_palette("red", "go_darker", 3, NULL, FALSE, TRUE, TRUE, "navy",
        "extra")
    Condition
      Error in `generate_palette()`:
      ! You supplied 1 more value than there are arguments in this function.
      i Please check the order of your arguments, or name them.

---

    Code
      generate_palette("red", "go_darker", color = "blue")
    Condition
      Error in `generate_palette()`:
      ! You supplied both `colour` and `color`.
      i These are the same argument spelled two ways, so I don't know which to choose; please use just one.

# the blend message is worded helpfully

    Code
      generate_palette("red", "go_darker", blend_colour = "blue")
    Message
      Because you supplied a `blend_colour`, the `modification` variable is set to "blend".
      i To use other modification options ("go_darker", "go_lighter" or "go_both_ways"), leave `blend_colour` as `NULL`.
    Output
      [1] "#FF0000" "#990066" "#3300CC"

# no-room warnings are worded helpfully

    Code
      generate_palette("white", "go_lighter")
    Condition
      Warning:
      There are no colours lighter than white, so all the colours in your palette are "#FFFFFF".
      i To create a palette from white, try `modification = "go_darker"` or supply a `blend_colour`.
    Output
      [1] "#FFFFFF" "#FFFFFF" "#FFFFFF"

---

    Code
      generate_palette("black", "go_darker")
    Condition
      Warning:
      There are no colours darker than black, so all the colours in your palette are "#000000".
      i To create a palette from black, try `modification = "go_lighter"` or supply a `blend_colour`.
    Output
      [1] "#000000" "#000000" "#000000"

---

    Code
      generate_palette("white", "go_both_ways")
    Condition
      Warning:
      There are no colours lighter than white, so the lighter half of your palette is all "#FFFFFF".
      i To create a palette from white, try `modification = "go_darker"`.
    Output
      [1] "#FFFFFF" "#FFFFFF" "#333333"

---

    Code
      generate_palette("black", "go_both_ways")
    Condition
      Warning:
      There are no colours darker than black, so the darker half of your palette is all "#000000".
      i To create a palette from black, try `modification = "go_lighter"`.
    Output
      [1] "#CCCCCC" "#000000" "#000000"

---

    Code
      suppressMessages(generate_palette("red", blend_colour = "#FF0000"))
    Condition
      Warning:
      `colour` and `blend_colour` are the same, so all the colours in your palette are "#FF0000".
      i To create a palette that goes from one colour to another, choose a different `blend_colour`.
    Output
      [1] "#FF0000" "#FF0000" "#FF0000"

---

    Code
      generate_palette("red", "#FF0000")
    Condition
      Warning:
      `colour` and `modification` are the same, so all the colours in your palette are "#FF0000".
      i To create a palette that goes from one colour to another, choose a different `modification`.
    Output
      [1] "#FF0000" "#FF0000" "#FF0000"

