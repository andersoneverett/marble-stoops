# Builds published measure pages from data/measures.csv: ballots/<year>/question-<letter>/index.qmd.
# Generates static Markdown/HTML directly (including first-occurrence glossary.yml popups) so
# `quarto render` does not need a separate R/Knitr session per measure.
# Runs before `quarto render`. Generated pages are not committed.
source("R/publication.R")

m <- read_measures()
b <- published_ballots()
s <- read_data("sources")
g <- read_glossary()
m <- m[m$cycle_id %in% b$cycle_id, , drop = FALSE]

unlink(Sys.glob("ballots/*/question-*"), recursive = TRUE)
for (year_dir in list.dirs("ballots", full.names = TRUE, recursive = FALSE)) {
  if (!length(list.files(year_dir, all.files = TRUE, no.. = TRUE))) {
    unlink(year_dir, recursive = TRUE)
  }
}

for (i in seq_len(nrow(m))) {
  r <- m[i, ]
  x <- b[b$cycle_id == r$cycle_id, , drop = FALSE]
  stopifnot(nrow(x) == 1L)
  dir <- file.path("ballots", x$year, paste0("question-", tolower(r$letter)))
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  body <- capture.output(measure_page(r$cycle_id, r$letter, measures = m, ballots = b, sources = s, glossary = g))
  page <- c(
    "---",
    sprintf('title: "Question %s: %s"', r$letter, yaml_escape(r$title)),
    sprintf('subtitle: "%s"', yaml_escape(x$title)),
    sprintf('description: "%s"', measure_description(r, x)),
    "body-classes: measure-page",
    "---",
    "",
    body
  )
  writeLines(page, file.path(dir, "index.qmd"), useBytes = TRUE)
}

cat(sprintf("Wrote %d published measure pages\n", nrow(m)))
