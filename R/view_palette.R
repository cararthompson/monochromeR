#' Easy way to view the created palette
#'
#' @param monochrome_palette Vector of hex colour codes and/or colour names,
#' or a `generate_palette()` call.
#' @param view_labels Logical. Whether or not the hex colour codes are shown
#' on the palette displayed in the plot window.
#' @param view_contrast Logical. If `view_labels` is TRUE,
#' `view_contrast = TRUE` (the default) adds the WCAG contrast ratio to each
#' label: each label shows the colour's contrast ratio with the colour the
#' label is written in (e.g. "vs black"). A title explains what to aim for: a
#' contrast over 7:1 for text and over 3:1 for shapes. See [contrast_ratio()].
#' Ratios are rounded down to one decimal place, so they never overstate the
#' contrast (e.g. 4.49:1 is shown as 4.4:1, not 4.5:1).
#' Changing `view_contrast` or `contrast_colours` from their defaults with
#' `view_labels = FALSE` gives a message, as they have no effect.
#' @param contrast_colours The colours the labels are written in, and that
#' the contrast ratios are calculated against: one or two recognised colour
#' names and/or hex colour codes. Defaults to `c("black", "white")`. The first
#' colour's labels are shown above the middle of each colour, and the second's
#' below. Labels say "vs" and the colour as you gave it (e.g. "vs #2C3D4F"),
#' or its name if you name the vector, e.g.
#' `c(text = "#2C3D4F", background = "#F5F0E6")`. As contrast works both
#' ways, a label written in your plot's background colour shows how well
#' shapes in each colour would stand out against that background.
#' @param ... `contrast_colors`, the US spelling of `contrast_colours`. Other
#' argument names give an error.
#'
#' @section Font:
#' Text is shown in Karla, which is bundled with the package, when the plot is
#' created for a graphics device that supports it: ragg devices (including
#' RStudio's AGG backend) and svglite. On other devices, such as `pdf()`, the
#' device's default font is used. To choose the font yourself, set
#' `options(monochromeR.font = "Karla")`, or `options(monochromeR.font = "")`
#' for the device default. If you save a Karla plot as a PDF, use
#' `ggplot2::ggsave(..., device = grDevices::cairo_pdf)`.
#'
#' @return A plot showing all the colours in the palette on the same row
#' @export
#'
#' @examples view_palette(c("#464E69", "#8C90A1", "#D1D2D9"))
#' view_palette(
#'   c("unripe" = "#89973d", "ripe" = "#e8b92f", "overripe" = "#a45e41")
#' )
#' view_palette(generate_palette("pink", "go_darker", n_colours = 3))
#' view_palette(c("#464E69", "#8C90A1", "#D1D2D9"), view_contrast = FALSE)
#' view_palette(
#'   c("#464E69", "#8C90A1", "#D1D2D9"),
#'   contrast_colours = c(text = "#2C3D4F", background = "#F5F0E6")
#' )
view_palette <- function(
  monochrome_palette,
  view_labels = TRUE,
  view_contrast = TRUE,
  contrast_colours = c("black", "white"),
  ...
) {
  apply_us_spellings(list(...), c(contrast_colors = "contrast_colours"))

  check_palette(monochrome_palette)
  check_flag(view_labels)
  check_flag(view_contrast)
  check_contrast_colours(contrast_colours)
  inform_unused_view_args(
    view_palette = TRUE,
    view_labels,
    view_contrast,
    contrast_colours
  )

  build_palette_plot(
    monochrome_palette,
    view_labels,
    view_contrast,
    contrast_colours
  )
}

# Internal helpers ------------------------------------------------------------

check_palette <- function(monochrome_palette, call = rlang::caller_env()) {
  if (!is.character(monochrome_palette) || length(monochrome_palette) == 0) {
    monochromeR_stop(
      c(
        paste(
          "{.arg monochrome_palette} must be a vector of hex colour codes",
          "and/or colour names, such as the output of {.fn generate_palette}."
        ),
        "x" = supplied_description(monochrome_palette)
      ),
      class = "palette",
      call = call
    )
  }
  colours_to_hex(monochrome_palette, "monochrome_palette", call = call)
  invisible()
}

check_contrast_colours <- function(
  contrast_colours,
  call = rlang::caller_env()
) {
  if (!is.character(contrast_colours) || !length(contrast_colours) %in% 1:2) {
    monochromeR_stop(
      c(
        paste(
          "{.arg contrast_colours} must be one or two colour names and/or",
          "hex colour codes (e.g. {.code c(\"black\", \"#F5F0E6\")})."
        ),
        "x" = supplied_description(contrast_colours)
      ),
      class = "contrast_colours",
      call = call
    )
  }
  colours_to_hex(contrast_colours, "contrast_colours", call = call)
  invisible()
}

default_contrast_colours <- c("black", "white")

# Let users know when view_labels, view_contrast or contrast_colours have been
# changed from their defaults but have no effect. Default values never
# trigger this, even when given explicitly (e.g. view_labels = TRUE with
# view_palette = FALSE), as they don't change anything.
inform_unused_view_args <- function(
  view_palette,
  view_labels,
  view_contrast,
  contrast_colours
) {
  labels_set <- !view_labels
  label_args <- c("view_contrast", "contrast_colours")
  label_args_set <- c(
    !view_contrast,
    !identical(contrast_colours, default_contrast_colours)
  )
  if (!view_palette) {
    unused <- c("view_labels", label_args)[c(labels_set, label_args_set)]
    if (length(unused) > 0) {
      monochromeR_inform(
        paste(
          "{.arg {unused}} only {?has/have} an effect when",
          "{.code view_palette = TRUE}."
        ),
        class = "unused_argument"
      )
    }
  } else if (!view_labels && any(label_args_set)) {
    unused <- label_args[label_args_set]
    monochromeR_inform(
      paste(
        "{.arg {unused}} only {?has/have} an effect when",
        "{.code view_labels = TRUE}."
      ),
      class = "unused_argument"
    )
  }
  invisible()
}

# Plot building ---------------------------------------------------------------
#
# build_palette_plot() puts the plot together from small pieces: the data
# (one row per colour), the tiles, the labels, the contrast title and the
# font. Only build_palette_plot() decides which pieces are needed.

build_palette_plot <- function(
  monochrome_palette,
  view_labels,
  view_contrast,
  contrast_colours = c("black", "white")
) {
  font <- palette_font()
  plot_data <- palette_plot_data(
    monochrome_palette,
    view_contrast,
    contrast_colours
  )

  plot <- palette_tiles(plot_data)
  if (view_labels) {
    plot <- plot + palette_label_layers(contrast_colours, font)
    if (view_contrast) {
      plot <- plot + contrast_title_layers()
    }
  }
  if (nzchar(font)) {
    plot <- plot + ggplot2::theme(text = ggplot2::element_text(family = font))
  }

  plot
}

# One row per colour: its position, its fill, and one label column per
# contrast colour (label_1, label_2) for the text written in that colour
palette_plot_data <- function(
  monochrome_palette,
  view_contrast,
  contrast_colours = c("black", "white")
) {
  labels <- palette_labels(monochrome_palette)
  colour_names <- contrast_colour_names(contrast_colours)
  label_columns <- lapply(seq_along(contrast_colours), function(i) {
    if (!view_contrast) {
      return(labels)
    }
    contrast_labels(
      labels,
      monochrome_palette,
      contrast_colours[[i]],
      colour_names[[i]]
    )
  })
  names(label_columns) <- paste0("label_", seq_along(contrast_colours))

  data.frame(
    x = seq_along(monochrome_palette),
    fill = unname(monochrome_palette),
    label_columns
  )
}

# The hex code, with the colour's name above it for named palettes
palette_labels <- function(monochrome_palette) {
  if (is.null(names(monochrome_palette))) {
    return(unname(monochrome_palette))
  }
  paste0("\"", names(monochrome_palette), "\"\n", monochrome_palette)
}

# Labels with each colour's contrast ratio against the text colour added
contrast_labels <- function(
  labels,
  monochrome_palette,
  text_colour,
  text_colour_name = text_colour
) {
  ratios <- contrast_ratio(monochrome_palette, text_colour)
  paste0(
    labels,
    "\nvs ",
    text_colour_name,
    "\n",
    format_contrast_ratio(ratios)
  )
}

# What the labels call each contrast colour: its name if it has one,
# otherwise the colour as given (e.g. "black" or "#F5F0E6")
contrast_colour_names <- function(contrast_colours) {
  colour_names <- names(contrast_colours)
  if (is.null(colour_names)) {
    return(unname(contrast_colours))
  }
  ifelse(nzchar(colour_names), colour_names, unname(contrast_colours))
}

palette_tiles <- function(plot_data) {
  ggplot2::ggplot(plot_data) +
    ggplot2::geom_tile(
      ggplot2::aes(x = .data$x, y = 1, fill = .data$fill),
      show.legend = FALSE
    ) +
    ggplot2::scale_fill_identity() +
    ggplot2::theme_void()
}

# One text layer per contrast colour, written in that colour: with two
# colours, the first above the middle of each tile and the second below; with
# one, in the middle. They use the plot's data, from palette_plot_data().
palette_label_layers <- function(contrast_colours, font) {
  heights <- if (length(contrast_colours) == 2) c(1.2, 0.8) else 1
  lapply(seq_along(contrast_colours), function(i) {
    ggplot2::geom_text(
      ggplot2::aes(
        x = .data$x,
        y = heights[[i]],
        label = .data[[paste0("label_", i)]]
      ),
      show.legend = FALSE,
      colour = unname(contrast_colours[[i]]),
      family = font,
      fontface = "bold"
    )
  })
}

contrast_title_layers <- function() {
  list(
    ggplot2::labs(title = contrast_title, subtitle = contrast_subtitle),
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold"),
      plot.margin = ggplot2::margin(10, 10, 10, 10)
    )
  )
}

contrast_title <- "Contrast check"
contrast_subtitle <- paste0(
  "For text, aim for a contrast over 7:1. ",
  "For shapes, aim for a contrast over 3:1.\n",
  "If the contrast is lower, consider adding an outline to the shape."
)
