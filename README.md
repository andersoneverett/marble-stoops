# Marble Stoops

A work of Baltimore urban history and political science grounded in asset-based community development (ABCD)—pairing five chapters with certified 2024 and 2026 Baltimore City ballot archives, a searchable edition of the City Charter, and a central civic glossary. Built with Quarto and R.

Published URL: https://andersoneverett.github.io/marble-stoops/

## Requirements

- [R](https://cran.r-project.org/) (4.2 or newer)
- [Quarto CLI](https://quarto.org/docs/get-started/)
- R packages listed in `DESCRIPTION`: `knitr`, `rmarkdown`, `xml2`, and `ggplot2` (plus optional `yaml`)

Install the required R packages once from R:

```r
install.packages(c("knitr", "rmarkdown", "xml2", "ggplot2", "yaml"))
```

## Build and preview locally

Measure pages (`ballots/*/question-*/`) and Charter pages (`charter/`) are generated from source files in `data/` and are not committed to Git. Run the root `build.R` script so those generated pages are created and validated before Quarto runs.

Build the project into `docs/`:

```sh
Rscript build.R
```

Build and start a live local preview server:

```sh
Rscript build.R preview
```

`build.R` runs the full pipeline in order:

1. `scripts/build_charter.R` — generates `charter/*.qmd` from `data/charter.xml`
2. `scripts/build_measures.R` — generates static `ballots/<year>/question-<letter>/index.qmd` pages from `data/measures.csv` (with automatic first-occurrence links to `glossary.yml`)
3. `scripts/check.R` — validates all CSV data, chapter/stat manifests, and source records
4. `quarto render` (or `quarto preview`) — runs regression checks and renders into `docs/`

## Civic glossary & shortcode support

Plain-language definitions live in `glossary.yml` and render on `glossary.qmd` as a searchable A–Z directory. Chapters use `{{< glossary "term" >}}` shortcodes backed by a self-contained Quarto extension in `_extensions/glossary/` (compatible with the `glossary:` config in `_quarto.yml`), so offline and CI builds work with zero extra downloads.

## Project structure

- `chapters/01.qmd`–`05.qmd` — five numbered chapters of Baltimore urban history and political science
- `glossary.yml` & `glossary.qmd` — central civic glossary data and A–Z directory
- `data/` — structured source records (`ballots.csv`, `measures.csv`, `sources.csv`, `datasets.csv`, `chapters.csv`, `stats.csv`, `charter.csv`, `charter-release.txt`, `charter.xml`, and local `data/raw/` staging)
- `_ballot_text/` — verbatim official ballot wording fragments
- `images/` — documentary visual assets (including `images/hero-stoops.png`)
- `styles.scss` — light/dark editorial theme (`cosmo` / `darkly` with `Newsreader` and `Archivo`)
- [AGENTS.md](AGENTS.md) — contributor and editorial workflow notes
