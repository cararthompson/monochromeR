library(ggplot2)

pal <- generate_palette(
  "#2c3d4f",
  modification = "go_both_ways",
  n_colors = 12,
  view_palette = FALSE
)

p <- ggplot(aes(x = 1, y = coord), data = dplyr::tibble(coord = c(1:7))) +
  geom_bar(
    aes(fill = as.character(coord)),
    position = "stack",
    stat = "identity",
    show.legend = F
  ) +
  scale_y_continuous(expand = 0) +
  scale_x_discrete(expand = 0) +
  scale_discrete_manual(aesthetics = "fill", values = pal[2:9]) +
  theme_void()
