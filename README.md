# Marble Stoops

A bounded, asset-based community development (ABCD) civic textbook and reference manual for Baltimore City—pairing five core chapters with plain-language ballot archives (2024 and 2026), a searchable City Charter, and a central Civic Glossary. Built with Quarto and R.

Live site: https://andersoneverett.github.io/marble-stoops/

## Requirements

- [R](https://cran.r-project.org/) (4.2 or newer recommended)
- [Quarto CLI](https://quarto.org/docs/get-started/)
- R packages listed in `DESCRIPTION`: `knitr`, `rmarkdown`, `xml2`, and `ggplot2`

Install the required R packages once from R:

```r
install.packages(c("knitr", "rmarkdown", "xml2", "ggplot2"))
```

## Build And Preview Locally

Measure pages (`ballots/*/question-*/`) and Charter pages (`charter/`) are generated from the source files in `data/` and are not committed to Git. Run the root `build.R` script so those generated pages are created and validated before Quarto runs.

Build the full site into `docs/`:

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
3. `scripts/check.R` — validates all CSV data and source records
4. `quarto render` (or `quarto preview`) — runs regression checks and renders the site

## Civic Glossary & Shortcode Support

Plain-language definitions live in `glossary.yml` and render on `glossary.qmd` as a searchable A–Z directory. Chapters use `{{< glossary "term" >}}` shortcodes backed by a self-contained Quarto extension in `_extensions/glossary/` (compatible with the `glossary:` config in `_quarto.yml`), so offline and CI builds work with zero extra downloads. If you prefer the upstream `debruine/quarto-glossary` extension, you can replace `_extensions/glossary/` with `quarto add debruine/quarto-glossary`.

## Project Structure

- `chapters/01.qmd`–`05.qmd` — numbered core textbook chapters
- `glossary.yml` & `glossary.qmd` — central civic glossary data and A–Z directory
- `data/` — ballot CSVs (`ballots.csv`, `measures.csv`, `sources.csv`) and `charter.xml`
- `_ballot_text/` — verbatim official ballot wording fragments
- `styles.scss` — light/dark editorial civic theme (`cosmo` / `darkly`)
