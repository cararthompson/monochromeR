#' Easy way to view the created palette
#'
#' @param monochrome_palette Vector of hex colour codes, or a `generate_palette()` call
#' @param view_labels Logical. If `view_palette` is set to TRUE, `view_labels` determines whether or
#' not the hex colour codes are shown on the palette displayed in the plot window.
#' @param view_contrast Logical. If `view_labels` is TRUE, `view_contrast = TRUE` (the default) adds
#' the WCAG contrast ratio to each label: the black label shows each colour's contrast
#' ratio with black text ("vs black"), and the white label its contrast ratio with
#' white text ("vs white"). A title explains what to aim for: a contrast over 7:1 for
#' text and over 3:1 for shapes. See [contrast_ratio()].
#' Ratios are rounded down to one decimal place, so they never overstate the contrast
#' (e.g. 4.49:1 is shown as 4.4:1, not 4.5:1).
#' Setting `view_contrast` with `view_labels = FALSE` gives a message, as it
#' has no effect.
#'
#' @section Font:
#' Text is shown in Karla, which is bundled with the package, when the plot is
#' created for a graphics device that supports it: ragg devices (including
#' RStudio's AGG backend) and svglite. On other devices, such as `pdf()`, the
#' device's default font is used. To choose the font yourself, set
#' `options(monochromeR.font = "Karla")`, or `options(monochromeR.font = "")` for
#' the device default. If you save a Karla plot as a PDF, use
#' `ggplot2::ggsave(..., device = grDevices::cairo_pdf)`.
#'
#' @return A plot showing all the colours in the palette on the same row
#' @export
#'
#' @examples view_palette(c("#464E69", "#8C90A1", "#D1D2D9"))
#' view_palette(c("unripe" = "#89973d", "ripe" = "#e8b92f", "overripe" = "#a45e41"))
#' view_palette(generate_palette("pink", "go_darker", n_colours = 3))
#' view_palette(c("#464E69", "#8C90A1", "#D1D2D9"), view_contrast = FALSE)
view_palette <- function(
  monochrome_palette,
  view_labels = TRUE,
  view_contrast = TRUE
) {
  check_palette(monochrome_palette)
  check_flag(view_labels)
  check_flag(view_contrast)
  inform_unused_view_args(
    view_palette = TRUE,
    view_labels,
    labels_set = FALSE,
    contrast_set = !missing(view_contrast)
  )

  build_palette_plot(monochrome_palette, view_labels, view_contrast)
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

# Let users know when view_labels / view_contrast have been set explicitly
# but have no effect. Defaults never trigger this.
inform_unused_view_args <- function(
  view_palette,
  view_labels,
  labels_set,
  contrast_set
) {
  if (!view_palette) {
    unused <- c("view_labels", "view_contrast")[c(labels_set, contrast_set)]
    if (length(unused) > 0) {
      monochromeR_inform(
        paste(
          "{.arg {unused}} only {?has/have} an effect when",
          "{.code view_palette = TRUE}."
        ),
        class = "unused_argument"
      )
    }
  } else if (!view_labels && contrast_set) {
    monochromeR_inform(
      paste(
        "{.arg view_contrast} only has an effect when",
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

build_palette_plot <- function(monochrome_palette, view_labels, view_contrast) {
  font <- palette_font()
  plot_data <- palette_plot_data(monochrome_palette, view_contrast)

  plot <- palette_tiles(plot_data)
  if (view_labels) {
    plot <- plot + palette_label_layers(font)
    if (view_contrast) {
      plot <- plot + contrast_title_layers()
    }
  }
  if (nzchar(font)) {
    plot <- plot + ggplot2::theme(text = ggplot2::element_text(family = font))
  }

  plot
}

# One row per colour: its position, fill and the labels shown on it in black
# text (above) and white text (below)
palette_plot_data <- function(monochrome_palette, view_contrast) {
  labels <- palette_labels(monochrome_palette)
  black_label <- labels
  white_label <- labels
  if (view_contrast) {
    black_label <- contrast_labels(labels, monochrome_palette, "black")
    white_label <- contrast_labels(labels, monochrome_palette, "white")
  }

  data.frame(
    x = seq_along(monochrome_palette),
    fill = unname(monochrome_palette),
    black_label = black_label,
    white_label = white_label
  )
}

# The hex code, with the colour's name above it for named palettes
palette_labels <- function(monochrome_palette) {
  if (is.null(names(monochrome_palette))) {
    return(unname(monochrome_palette))
  }
  paste0("\"", names(monochrome_palette), "\"\n", monochrome_palette)
}

# Labels with each colour's contrast ratio against black or white text added
contrast_labels <- function(labels, monochrome_palette, text_colour) {
  ratios <- contrast_ratio(monochrome_palette, text_colour)
  paste0(labels, "\nvs ", text_colour, "\n", format_contrast_ratio(ratios))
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

# Black labels above the middle of each tile, white labels below. They use
# the plot's data, from palette_plot_data().
palette_label_layers <- function(font) {
  list(
    ggplot2::geom_text(
      ggplot2::aes(x = .data$x, y = 1.2, label = .data$black_label),
      show.legend = FALSE,
      family = font,
      fontface = "bold"
    ),
    ggplot2::geom_text(
      ggplot2::aes(x = .data$x, y = 0.8, label = .data$white_label),
      show.legend = FALSE,
      colour = "white",
      family = font,
      fontface = "bold"
    )
  )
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
