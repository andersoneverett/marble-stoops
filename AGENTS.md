# Marble Stoops: notes for people and AI assistants

**Marble Stoops** is an independent civic reference for Baltimore City grounded in asset-based community development (ABCD), built with Quarto and R and published with GitHub Pages (`https://andersoneverett.github.io/marble-stoops/`). Its public tools are the Ballot archive (2024 and 2026), the Baltimore City Charter, and the Civic glossary, alongside unlisted chapter previews (`chapters/01.qmd`–`05.qmd`). Readers are Baltimore residents and researchers, so empirical rigor, plain language, and neutrality matter more than cleverness.

## Workflow

- Commit changes directly to `main`. Do not create branches or pull requests for the project.
- Keep changes focused and verify the data checks, regression checks, and rendered build. State clearly when a check could not be run.
- Use `Rscript build.R` for a full build and `Rscript build.R preview` for local preview (`build.R` runs `scripts/build_charter.R`, `scripts/build_measures.R`, `scripts/check.R`, and `quarto render`/`preview`).

## Where things live

- `chapters/01.qmd`–`chapters/05.qmd` are unlisted chapter files (`search: false` and `<meta name="robots" content="noindex" />` in `chapters/_metadata.yml`) kept out of navigation until drafted. Keep filenames and URLs (`chapters/01.html`–`05.html`) permanently stable.
- `data/chapters.csv` (`number`, `slug`, `title`, `era`, `status`, `summary`, `path`) stores the chapter manifest (`read_chapters()`, `render_chapter_list()`), and `data/stats.csv` (`order`, `value`, `label`) drives the homepage pillar doors (`read_stats()`, `render_pillar_doors()`).
- `data/measures.csv` is the only place ballot measure facts are entered: one row per ballot question, using a fixed 18-column schema (`cycle_id`, `letter`, `type`, `title`, `if_approved`, `proposer`, `arguments_for`, `arguments_against`, `topics`, `keywords`, `text_source`, `origin_source`, `outcome`, `status`, `for_votes`, `against_votes`, `results_checked`, `result_source`). Valid `type` values are `"Bond"` and `"Charter Change"`; valid `proposer` values are `"City Council"` and `"Citizen Petition"`. Never hardcode measure facts into a `.qmd` page.
- `data/ballots.csv` has one row per ballot cycle (title like `"2026 Ballot"`, date, narrative paragraph, and `published` flag). The narrative is shown on the Ballot archive page (`ballots/index.qmd`); write it from the data in `measures.csv` and update it if the data changes.
- `R/publication.R` holds the page builders (`measure_page()`, `ballot_archive()`, `featured_ballot()`, `glossary_directory()`), homepage builders (`read_chapters()`, `read_stats()`, `render_stats_strip()`, `render_chapter_list()`, `render_pillar_doors()`, `render_latest_results()`, `render_certified_results_table()`), narrative query/cross-link helpers (`filter_measures()`, `summarize_measures()`, `measure_link()`, `chapter_measures_table()`), and supplemental dataset loaders (`read_datasets()`, `read_dataset()`).
- Supplemental datasets follow a reproducible staging pipeline:
  1. Download raw source files locally into `data/raw/` (gitignored except `data/raw/.gitkeep`; raw files remain local and immutable).
  2. Write a reproducible prep script `scripts/prep_<slug>.R` that cleans raw inputs into `data/<slug>.csv` or `data/<slug>.rds`.
  3. Register the processed dataset in `data/datasets.csv` (`dataset_id`, `title`, `chapter`, `file_path`, `source_id`, `unit_of_analysis`, `snapshot_date`, `status`, `notes`) and register its `source_id` in `data/sources.csv`.
  4. Load datasets in chapters via `read_dataset("<dataset_id>")` rather than hardcoding file paths; `scripts/check.R` validates schema columns, `source_id` registration, and file existence for every `status == "active"` entry.
- `scripts/build_measures.R` writes static Markdown/HTML measure pages (`ballots/<year>/question-<letter>/index.qmd`) with automatic first-occurrence `glossary.yml` click-popups in prose (`if_approved`, `arguments_for`, `arguments_against`), and `scripts/build_charter.R` writes the Charter pages (`charter/*.qmd`) from `data/charter.xml` and `data/charter.csv`. Both run before `quarto render`, and their output is not committed.
- `glossary.yml` holds the central plain-language civic glossary. `glossary.qmd` renders the searchable A–Z civic glossary directory. `_extensions/glossary/glossary.lua` provides local `{{< glossary "term" >}}` shortcode support matching the `glossary:` configuration in `_quarto.yml`.
- `data/sources.csv` holds each source once (title, publisher, URL, dates, notes). Any link used in `arguments_for` or `arguments_against` must be registered here; `scripts/check.R` enforces it, and each measure page lists those sources under Sources.
- `_ballot_text/` holds the official question wording, copied verbatim from the official source, including apparent errors. Do not edit or "fix" it, and never inject glossary popups into the official quotation. Explain material source anomalies outside the quotation; never silently correct them.
- `styles.scss` is the single light-only Quarto theme stylesheet (paired with `cosmo`). All hex tokens are defined in `:root` (`--marble`, `--paper`, `--card`, `--ink`, `--brick`, `--teal`, `--gold`, `--bb-*`); do not type hex colors elsewhere. `R/theme.R` reads `--bb-*` colors from `styles.scss` for `ggplot2` charts.
- `DESCRIPTION` declares R version (`Depends: R (>= 4.2)`), required packages (`knitr`, `rmarkdown`, `xml2`, `ggplot2`), and optional `yaml`.
- Validation and diagnostic scripts:
  - `Rscript scripts/check.R` — validates `data/*.csv` (including `data/datasets.csv`, `data/chapters.csv`, and `data/stats.csv`) and `_ballot_text/`; `--links` (with optional `--strict`) checks external URLs across `chapters/`, `ballots/`, `_ballot_text/`, and root `.qmd` pages (run weekly by `.github/workflows/links.yml`).
  - `Rscript scripts/test_publication.R` — runs regression checks on official wording preservation, result cards, archival headings, glossary loading, homepage builders, `R/publication.R` query/link helpers, and `read_datasets()`/`read_dataset()`.
  - `Rscript scripts/check_site.R docs /marble-stoops/` (and `--self-test`) — validates internal HTML links, anchors, and assets in the rendered `docs/` output.
  - `Rscript scripts/diagnose_charter_citations.R` — reports resolved and unresolved `<cite>` targets in `data/charter.xml`.
- Search is site-wide (top menu). Public pages are searchable by default (`_metadata.yml`); unlisted chapters set `search: false` and `noindex` in `chapters/_metadata.yml`.
- Page addresses are permanent. Never rename or reuse a chapter's or measure's address (`chapters/01.html`–`05.html`, `ballots/<year>/question-<letter>/`); if a page must move, leave a redirect.

## Writing

- Plain language, short sentences, about an 8th grade reading level, in sentence case for UI labels and section headings.
- `if_approved` states what the measure does (or would do) and the facts that go with it: amounts, dates, and who decides what. It does not repeat the official wording.
- Neutral. Never endorse, recommend a vote, or use loaded words.
- An approved measure is an election outcome, not proof that anything was built, funded, or carried out. Do not repeat disclaimers on every page; the About page carries that context.
- Keep ballot titles in sentence case while preserving proper nouns.

## Arguments and sources

- `arguments_for` and `arguments_against` are markdown. Link each source where it is used, for example `[Nate Golden](https://example.org/story)`, and escape dollar signs as `\$`.
- Fill them only from sources that were actually read. Check each claim against the article before writing it, and attribute it to whoever made it. Label estimates as estimates.
- Prefer government records, the official election site, and public media. Avoid paywalled sources.
- Never invent quotes, numbers, or dates. If a source is unclear, leave the cell blank.

## Results

- Vote counts come from the State Board of Elections results page named in `sources.csv`. When refreshing, update every affected row and the source's refresh time in `sources.csv`.
- `status` must be `"Unofficial"` for preliminary/election-night returns and `"Certified"` only once final official returns are published by the State Board of Elections. The Ballot archive page shows each ballot's status line from these values.
- Each result card includes the review date via `<time datetime="...">`. A zero-total snapshot displays no outcome or vote percentages.
- Passed outcomes use patina teal (`--teal-bg` / `--teal`); Failed outcomes use brick (`--brick-bg` / `--brick`); the winning side in vote bars and chart fills is teal (`--teal` / `--bb-gold`) and the other side is brick (`--brick` / `--bb-purple`).

## Keywords

- `keywords` are 2 to 8 everyday words or phrases a resident might search for, separated by semicolons (for example `"baby bonus"`). They differ from `topics`, which is a fixed list.

## Changing the code

- Do not add columns to `data/measures.csv` unless strictly necessary; any new column requires three edits: `measure_columns` in `R/publication.R`, the page display (`measure_page` in `R/publication.R`), and a rule in `scripts/check.R`.
- Keep it simple. Do not add files, columns, or options that nothing uses.
