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

build_palette_plot <- function(monochrome_palette, view_labels, view_contrast) {
  font <- palette_font()

  palette_tiles <- ggplot2::ggplot() +
    ggplot2::geom_tile(
      ggplot2::aes(
        x = c(1:length(monochrome_palette)),
        y = rep(1, length(monochrome_palette)),
        fill = monochrome_palette
      ),
      show.legend = F
    ) +
    ggplot2::scale_fill_identity() +
    ggplot2::theme_void()

  if (is.null(names(monochrome_palette))) {
    label_vector <- monochrome_palette
  } else {
    label_vector <- paste0(
      "\"",
      names(monochrome_palette),
      "\"\n",
      monochrome_palette
    )
  }

  black_labels <- label_vector
  white_labels <- label_vector
  if (view_contrast == TRUE) {
    black_labels <- paste0(
      label_vector,
      "\nvs black\n",
      format_contrast_ratio(contrast_ratio(monochrome_palette, "black"))
    )
    white_labels <- paste0(
      label_vector,
      "\nvs white\n",
      format_contrast_ratio(contrast_ratio(monochrome_palette, "white"))
    )
  }

  if (view_labels == TRUE) {
    palette_tiles <- palette_tiles +
      ggplot2::geom_text(
        ggplot2::aes(
          x = c(1:length(monochrome_palette)),
          y = rep(1.2, length(monochrome_palette)),
          label = black_labels
        ),
        show.legend = F,
        family = font,
        fontface = "bold"
      ) +
      ggplot2::geom_text(
        ggplot2::aes(
          x = c(1:length(monochrome_palette)),
          y = rep(0.8, length(monochrome_palette)),
          label = white_labels
        ),
        show.legend = F,
        colour = "white",
        family = font,
        fontface = "bold"
      )

    if (view_contrast == TRUE) {
      palette_tiles <- palette_tiles +
        ggplot2::labs(title = contrast_title, subtitle = contrast_subtitle) +
        ggplot2::theme(
          plot.title = ggplot2::element_text(face = "bold"),
          plot.margin = ggplot2::margin(10, 10, 10, 10)
        )
    }
  }

  if (nzchar(font)) {
    palette_tiles <- palette_tiles +
      ggplot2::theme(text = ggplot2::element_text(family = font))
  }

  palette_tiles
}

contrast_title <- "Contrast check"
contrast_subtitle <- paste0(
  "For text, aim for a contrast over 7:1. For shapes, aim for a contrast over 3:1.\n",
  "If the contrast is lower, consider adding an outline to the shape."
)
