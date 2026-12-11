# Chart theme that uses the same --bb-* colors as styles.scss (read from that file, so they never drift apart).
bb_colors <- function(css = if (file.exists("styles.scss")) "styles.scss" else "styles.css") {
  if (!file.exists(css)) stop("Stylesheet not found: ", css)
  x <- paste(readLines(css, encoding = "UTF-8", warn = FALSE), collapse = "\n")
  m <- regmatches(x, gregexpr("--bb-[a-z0-9-]+\\s*:\\s*#[0-9A-Fa-f]{6}", x, perl = TRUE))[[1]]
  if (!length(m)) stop("No --bb-* hex color definitions found in ", css)
  names_vec <- sub("^--bb-([a-z0-9-]+)\\s*:.*$", "\\1", m, perl = TRUE)
  vals_vec <- sub("^--bb-[a-z0-9-]+\\s*:\\s*", "", m, perl = TRUE)
  keep <- !duplicated(names_vec)
  stats::setNames(vals_vec[keep], names_vec[keep])
}

theme_ballot <- function(base_size = 12, colors = bb_colors()) {
  ggplot2::theme_minimal(base_size = base_size, base_family = "sans") +
    ggplot2::theme(
      text = ggplot2::element_text(color = colors[["black"]]),
      plot.background = ggplot2::element_rect(fill = colors[["white"]], color = NA),
      panel.background = ggplot2::element_rect(fill = colors[["white"]], color = NA),
      panel.grid.major.x = ggplot2::element_blank(),
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major.y = ggplot2::element_line(color = colors[["line"]], linewidth = 0.3),
      axis.text = ggplot2::element_text(color = colors[["gray"]]),
      axis.title = ggplot2::element_text(color = colors[["gray"]]),
      axis.ticks = ggplot2::element_line(color = colors[["line"]]),
      plot.title = ggplot2::element_text(family = "serif", face = "bold", size = ggplot2::rel(1.4), color = colors[["black"]]),
      plot.subtitle = ggplot2::element_text(color = colors[["gray"]]),
      plot.caption = ggplot2::element_text(color = colors[["gray"]], hjust = 0),
      strip.text = ggplot2::element_text(face = "bold", hjust = 0, color = colors[["black"]]),
      legend.position = "bottom",
      legend.title = ggplot2::element_blank()
    )
}

# The majority side (or a passed measure) is gold; the other side (or a failed measure) is purple.
scale_fill_ballot <- function(colors = bb_colors()) {
  ggplot2::scale_fill_manual(values = c(
    Majority = colors[["gold"]], Minority = colors[["purple"]],
    Passed = colors[["gold"]], Failed = colors[["purple"]]
  ))
}
