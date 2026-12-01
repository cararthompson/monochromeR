monochromeR: an easy way to create monochrome colour palettes
================

<!-- badges: start -->

[![CRAN
status](https://www.r-pkg.org/badges/version/monochromeR)](https://CRAN.R-project.org/package=monochromeR)
[![R-CMD-check](https://github.com/cararthompson/monochromeR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/cararthompson/monochromeR/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/cararthompson/monochromeR/graph/badge.svg)](https://app.codecov.io/gh/cararthompson/monochromeR)
<!-- badges: end -->

![](inst/figures/logo-social.PNG)

## What does the package do?

This package generates a monochrome palette from a starting colour for a
specified number of colours. Users can decide whether to go darker,
lighter, or both ways from that starting colour, or to blend it towards
a second colour. Colours can be provided as a vector of rgb values
(e.g. `c(15, 75, 99)`), a hex colour code (e.g. `#0F4B63`) or a
recognised colour name (e.g. `"purple"`).

The package can also be use to display any palette as a ggplot object in
the plot window, with or without hex colour code labels. By default, the
labels also show how well black and white contrast with each colour, to
help you check the accessibility of your palette.

## How can I use it?

This package is available on [CRAN](https://cran.r-project.org/), so can
be installed using `install.packages("monochromeR")`.

Alternatively, to install it from here, use
`remotes::install_github("cararthompson/monochromeR")`. (To do this, you
need to have installed the `remotes` package. To do that, use
`install.packages("remotes")`.)

## Can we see some examples?

Sure! Here goes. To make the examples easy to read, I will use
recognised colour names rather than hex codes or rgb values.

### Generate monochrome palettes with `generate_palette()`

``` r
library(monochromeR)

generate_palette(
  "navy",
  modification = "go_lighter",
  n_colours = 5,
  view_palette = TRUE
)
```

![](README_files/figure-gfm/unnamed-chunk-1-1.png)<!-- -->

    ## [1] "#000080" "#323299" "#6666B2" "#9999CC" "#CCCCE5"

The functions allow for British spelling and US spelling of
colour/color.

``` r
generate_palette(
  "navy",
  modification = "go_darker",
  n_colors = 5,
  view_palette = TRUE,
  view_labels = FALSE
)
```

![](README_files/figure-gfm/unnamed-chunk-2-1.png)<!-- -->

    ## [1] "#000080" "#000066" "#00004C" "#000033" "#000019"

With more colours, the hex codes get harder to view in the plot. They
are printed in the console when the function is called on its own, and
can also be assigned to an object for later use.

``` r
navy_palette <- generate_palette(
  "navy",
  modification = "go_both_ways",
  n_colours = 20,
  view_palette = TRUE,
  view_labels = FALSE
)
```

![](README_files/figure-gfm/unnamed-chunk-3-1.png)<!-- -->

``` r
navy_palette
```

    ##  [1] "#CCCCE5" "#B6B6DA" "#A1A1D0" "#8B8BC5" "#7676BA" "#6060B0" "#4B4BA5"
    ##  [8] "#35359A" "#202090" "#0A0A85" "#00007A" "#00006F" "#000065" "#00005A"
    ## [15] "#00004F" "#000044" "#000039" "#00002F" "#000024" "#000019"

To blend two colours together, give the second colour as the
`modification`:

``` r
generate_palette(
  "navy",
  "pink",
  n_colours = 10,
  view_palette = TRUE,
  view_labels = FALSE
)
```

![](README_files/figure-gfm/unnamed-chunk-4-1.png)<!-- -->

    ##  [1] "#000080" "#161186" "#2D228D" "#433394" "#5A449A" "#7155A1" "#8866A8"
    ##  [8] "#9E77AE" "#B588B5" "#CC99BC"

If you ask for something that isn’t possible, such as going lighter from
white, `generate_palette()` will let you know, and the error messages
aim to point you towards a fix.

### Get the hex colour code from an rgb or rgba vector

``` r
# Get hex code from rgb
rgb_to_hex(c(15, 75, 99))
```

    ## [1] "#0F4B63"

``` r
# Get hex code from rgba
rgba_to_hex(c(15, 75, 99, 0.8))
```

    ## [1] "#3E6E82"

### Get the rgb values from a hex code

``` r
# Get the rgb values from the hex code
hex_to_rgb("#FFFFFF")
```

    ##   r   g   b 
    ## 255 255 255

``` r
# Get the rgb values from the hex code
hex_to_rgb("#0F4B63")
```

    ##  r  g  b 
    ## 15 75 99

``` r
# Get the rgb values for several colours at once
hex_to_rgb(c("unripe" = "#89973d", "ripe" = "#e8b92f"))
```

    ##          r   g  b
    ## unripe 137 151 61
    ## ripe   232 185 47

The output can be passed straight to the other functions. For example,
to get a lighter version of a colour, as it would look at 70% opacity on
a white background:

``` r
rgba_to_hex(c(hex_to_rgb("#0F4B63"), 0.7))
```

    ## [1] "#578191"

``` r
colours <- c("pink", "#2c3d4f")
purrr::map_vec(colours, \(x) rgba_to_hex(c(hex_to_rgb(x), 0.7)))
```

    ## [1] "#FFD2DA" "#6B7783"

### View any palette, with or without labels

``` r
view_palette(c("pink", "#2c3d4f", "orange", "darkgreen"), view_labels = FALSE)
```

![](README_files/figure-gfm/unnamed-chunk-8-1.png)<!-- -->

``` r
view_palette(c(
  wesanderson::wes_palettes$Moonrise1,
  wesanderson::wes_palettes$Moonrise2[1:2]
))
```

![](README_files/figure-gfm/unnamed-chunk-9-1.png)<!-- -->

From version 0.2.0 onwards, if you have created a named vector for your
colours (which I highly recommend!), the names you have provided are
displayed alongside the hex codes.

``` r
banana_palette <- c(
  "unripe" = "#89973d",
  "ripe" = "#e8b92f",
  "overripe" = "#a45e41"
)

view_palette(banana_palette)
```

![](README_files/figure-gfm/unnamed-chunk-10-1.png)<!-- -->

## Check the contrast of your palette

From version 0.3.0 onwards, the labels show the [WCAG contrast
ratio](https://www.w3.org/WAI/WCAG21/Understanding/contrast-minimum.html)
between each colour and black and white. For text, aim for a contrast
over 7:1; for shapes, aim for a contrast over 3:1. The ratios are
rounded down, so they never overstate the contrast. To hide them, use
`view_contrast = FALSE`.

``` r
view_palette(banana_palette, view_contrast = FALSE)
```

![](README_files/figure-gfm/unnamed-chunk-11-1.png)<!-- -->

To get the contrast ratios themselves, use `contrast_ratio()`. It
compares each colour against white by default, or against any other
colour you choose.

``` r
contrast_ratio(banana_palette)
```

    ##   unripe     ripe overripe 
    ## 3.202342 1.840202 4.934309

``` r
contrast_ratio(banana_palette, against = "black")
```

    ##    unripe      ripe  overripe 
    ##  6.557701 11.411793  4.255915

Where colours have a contrast ratio lower than 3, adding an outline
which does have sufficient contrast to the shape allows you to use them
in a way that remains accessible (e.g. `geom_point` with `shape = 21`).

## Easily pass the output to functions which check accessibility

Version 0.1.3 onwards exports a ggplot object, which can be passed to
functions such as colorblindr::cvd_grid() to check how the palette is
perceived by people with different visual perception. With
`view_labels = TRUE`, the labels are displayed in black and white on top
of the colour, to allow users to easily see how readable the text is.

``` r
view_palette(c("pink", "#2c3d4f", "orange", "darkgreen"), view_labels = TRUE)
```

![](README_files/figure-gfm/unnamed-chunk-13-1.png)<!-- -->

``` r
colorblindr::cvd_grid()
```

    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database
    ## Warning in grid.Call(C_stringMetric, as.graphicsAnnot(x$label)): font family
    ## 'Karla' not found in PostScript font database

![](README_files/figure-gfm/unnamed-chunk-14-1.png)<!-- -->

## Worked examples: using `monochromeR` within datavisualisations

### Using `generate_palette` within `scale_colour_manual()`

Here’s a simple example, using `{monochromeR}`’s `generate_palette()` to
create a colour palette on the fly within `ggplot()`.

``` r
library(ggplot2)
library(monochromeR)

penguin_plot <- penguins |>
  ggplot() +
  geom_point(
    aes(
      x = flipper_len,
      y = bill_len,
      fill = species,
      size = body_mass
    ),
    alpha = 0.8,
    shape = 21
  ) +
  labs(
    title = "Perfectly proportional penguins",
    subtitle = paste(
      "Each dot represents a penguin.",
      "The bigger the dot, the heavier the penguin. \nLook at them go!"
    ),
    x = "Flipper length (mm)",
    y = "Bill length (mm)"
  ) +
  scale_size(guide = "none") +
  theme_minimal() +
  theme(
    text = element_text(family = "Karla"),
    plot.subtitle = element_text(margin = margin(6, 0, 12, 0)),
    legend.title = element_blank(),
    legend.position = "top"
  )

penguin_plot
```

![](README_files/figure-gfm/unnamed-chunk-15-1.png)<!-- -->

``` r
penguin_plot <- penguin_plot +
  scale_fill_manual(
    values = generate_palette(
      "orange",
      "go_both_ways",
      n_colours = 3
    )
  )

penguin_plot
```

![](README_files/figure-gfm/unnamed-chunk-15-2.png)<!-- -->

### Creating a unified aesthetic across all aspects of the dataviz

Here’s an example using `{monochromeR}`’s `generate_palette()` to
generate all the colours used in the plot, resulting in a more polished
look with minimal effort.

``` r
penguin_palette <- generate_palette(
  c(15, 75, 99),
  modification = "go_both_ways",
  n_colours = 8,
  view_palette = TRUE,
  view_labels = FALSE
)
```

![](README_files/figure-gfm/unnamed-chunk-16-1.png)<!-- -->

``` r
penguins |>
  ggplot() +
  geom_point(
    aes(
      x = flipper_len,
      y = bill_len,
      fill = species,
      colour = species,
      size = body_mass
    ),
    alpha = 0.8,
    shape = 21,
    stroke = 0.2
  ) +
  labs(
    title = "Perfectly proportional penguins",
    subtitle = paste(
      "Each dot represents a penguin.",
      "The bigger the dot, the heavier the penguin. Look at them go!"
    ),
    x = "Flipper length (mm)",
    y = "Bill length (mm)"
  ) +
  scale_size(guide = "none") +
  scale_fill_manual(values = penguin_palette[c(1, 3, 5)]) +
  scale_colour_manual(values = penguin_palette[c(8, 8, 1)]) +
  theme_minimal() +
  theme(
    text = element_text(family = "Karla", colour = penguin_palette[2]),
    legend.title = element_blank(),
    legend.position = "top",
    plot.background = element_rect(
      fill = penguin_palette[8],
      colour = penguin_palette[8]
    ),
    panel.grid = element_line(colour = penguin_palette[7]),
    panel.background = element_rect(
      fill = penguin_palette[8],
      colour = penguin_palette[8]
    ),
    axis.text = element_text(colour = penguin_palette[3]),
    plot.title = element_text(
      colour = penguin_palette[1],
      hjust = 0,
      size = rel(1.5),
      face = "bold"
    ),
    plot.subtitle = ggtext::element_textbox_simple(
      colour = penguin_palette[2],
      margin = margin(6, 0, 12, 0),
      hjust = 0
    ),
    plot.margin = margin_auto(24)
  )
```

![](README_files/figure-gfm/unnamed-chunk-17-1.png)<!-- -->

## Extra resources

<h3>

Accessibility in dataviz
</h3>

- Here’s [a talk I gave on the
  topic](https://www.cararthompson.com/talks/on-brand-accessibility/),
  with a bunch of resources listed under the slides

### Here are some resources I found helpful in making this package

- **For the mechanics of how to make a package**: [Your first R package
  in 1
  hour](https://www.pipinghotdata.com/posts/2020-10-25-your-first-r-package-in-1-hour/),
  a tutorial by Shannon Pileggi
- **For the colour conversions**: [This thread on
  StackOverflow](https://stackoverflow.com/questions/60977641/r-function-for-rgba-to-hex-colour-conversion)
- **For the logo**: [The hexSticker
  package](https://github.com/GuangchuangYu/hexSticker) by Guangchuang
  Yu

### Bugs and queries

I’ve done my best to make the functions in this package user-friendly,
and to make the error messages easy to understand. If you come across a
bug or an error message that doesn’t make sense, or if there’s something
you think would make this package better, [please let me
know](https://github.com/cararthompson/monochromeR/issues)!
