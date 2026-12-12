source("R/publication.R")
normalize <- function(x) trimws(gsub("[[:space:]]+", " ", paste(x, collapse = " ")))

m <- read_measures()
stopifnot(nrow(m) > 0L)
for (i in seq_len(nrow(m))) {
  r <- m[i, ]
  lines <- readLines(r$text_path, encoding = "UTF-8", warn = FALSE)
  quoted <- sub("^> ?", "", lines[startsWith(lines, ">")])
  extracted <- official_narrative(r$text_path)$paras
  stopifnot(length(extracted) > 0L, identical(normalize(quoted), normalize(extracted)))
  question <- paste(capture.output(measure_question(r)), collapse = "\n")
  for (paragraph in extracted) stopifnot(grepl(paragraph, question, fixed = TRUE))
  if (nzchar(r$outcome)) {
    result <- paste(capture.output(measure_result(r)), collapse = "\n")
    stopifnot(grepl(paste0('datetime="', r$results_checked, '"'), result, fixed = TRUE))
    stopifnot(!grepl("NaN|Inf%", result))
  }
}

f <- m[m$cycle_id == "2026-general" & m$letter == "F", , drop = FALSE]
stopifnot(nrow(f) == 1L)
f_text <- paste(official_narrative(f$text_path)$paras, collapse = "\n\n")
for (date in c("November 7, 2028", "December 5, 2028", "December 3, 2026")) stopifnot(grepl(date, f_text, fixed = TRUE))
stopifnot(grepl("Voting for", f_text, fixed = TRUE), grepl("Voting against", f_text, fixed = TRUE))

g <- m[m$cycle_id == "2026-general" & m$letter == "G", , drop = FALSE]
stopifnot(nrow(g) == 1L)
g_text <- paste(official_narrative(g$text_path)$paras, collapse = "\n\n")
stopifnot(grepl("LEGISLATION, BUDGET, AND BOARD OF ESTIMATES\n\nQuestion G", g_text, fixed = TRUE))
g_page <- paste(capture.output(measure_question(g)), collapse = "\n")
stopifnot(grepl("Source note:", g_page, fixed = TRUE))
# Ensure 2026 ballot choices render as a flat list (no broken nested indentation on AGAINST)
stopifnot(
  grepl("\n* FOR Charter Amendment\n* AGAINST Charter Amendment", g_page, fixed = TRUE),
  !grepl("  * AGAINST", g_page, fixed = TRUE)
)
# Ensure measure_description() returns complete sentence without truncation or repeated Question prefix
b_all <- read_data("ballots")
for (i in seq_len(nrow(m))) {
  r <- m[i, ]
  bx <- b_all[b_all$cycle_id == r$cycle_id, , drop = FALSE][1, ]
  desc <- measure_description(r, bx)
  stopifnot(!grepl("\\.\\.\\.$", desc), !startsWith(desc, "Question "))
}

zero <- f
zero$for_votes <- "0"; zero$against_votes <- "0"; zero$outcome <- "Failed"
zero_result <- paste(capture.output(measure_result(zero)), collapse = "\n")
stopifnot(grepl("No votes reported", zero_result, fixed = TRUE), !grepl("NaN|vote-bar|Failed", zero_result))

# Archival measure_page() headings & back-link checks
stopifnot(
  identical(measure_effect_heading("Passed"), "What it does"),
  identical(measure_effect_heading("Failed"), "What it would have done"),
  identical(measure_effect_heading(""), "What it would do")
)
page_2026_f <- paste(capture.output(measure_page("2026-general", "F")), collapse = "\n")
stopifnot(
  grepl("(../../index.qmd#ballot-2026)", page_2026_f, fixed = TRUE),
  grepl("## What it does", page_2026_f, fixed = TRUE),
  !grepl("## If Approved", page_2026_f, fixed = TRUE),
  !grepl("Also known as:", page_2026_f, fixed = TRUE),
  !grepl("Snapshot checked", page_2026_f, fixed = TRUE),
  regexpr("## What it does", page_2026_f, fixed = TRUE) < regexpr("## The question", page_2026_f, fixed = TRUE),
  grepl('class="glossary"', page_2026_f, fixed = TRUE)
)
page_2024_h <- paste(capture.output(measure_page("2024-general", "H")), collapse = "\n")
stopifnot(
  grepl("(../../index.qmd#ballot-2024)", page_2024_h, fixed = TRUE),
  grepl("## What it would have done", page_2024_h, fixed = TRUE)
)

# Narrative query helper checks: filter_measures()
stopifnot(
  nrow(filter_measures()) == nrow(m),
  nrow(filter_measures(type = "Bond")) == 8L,
  nrow(filter_measures(type = "Charter Change")) == 9L,
  nrow(filter_measures(proposer = "Citizen Petition")) == 2L,
  nrow(filter_measures(proposer = "City Council")) == 15L,
  nrow(filter_measures(cycle_id = "2026-general", type = "Bond")) == 4L,
  nrow(filter_measures(outcome = "Failed")) == 1L,
  nrow(filter_measures(topic = "Housing")) >= 3L
)

# Summary helper checks: summarize_measures()
sm <- summarize_measures(m)
stopifnot(
  all(c("cycle_id", "type", "proposer", "n_measures", "n_passed", "n_failed", "n_pending", "bond_dollars", "bond_millions") %in% names(sm)),
  sum(sm$n_measures) == nrow(m)
)
b2026 <- sm[sm$cycle_id == "2026-general" & sm$type == "Bond", , drop = FALSE]
b2024 <- sm[sm$cycle_id == "2024-general" & sm$type == "Bond", , drop = FALSE]
c2026 <- sm[sm$cycle_id == "2026-general" & sm$type == "Charter Change", , drop = FALSE]
stopifnot(
  nrow(b2026) == 1L, identical(b2026$bond_millions, 280),
  nrow(b2024) == 1L, identical(b2024$bond_millions, 250),
  all(is.na(c2026$bond_dollars))
)

# Cross-link & chapter table helper checks: measure_link() and chapter_measures_table()
lnk_ch <- measure_link("2026-general", "A")
lnk_root <- measure_link("2024-general", "H", label = "2024 Question H", from = "root")
lnk_bal <- measure_link("2026-general", "I", from = "ballots")
stopifnot(
  identical(lnk_ch, "[2026 Question A: Affordable housing](../ballots/2026/question-a/index.qmd)"),
  identical(lnk_root, "[2024 Question H](ballots/2024/question-h/index.qmd)"),
  identical(lnk_bal, "[2026 Question I: Baltimore Baby Fund](2026/question-i/index.qmd)")
)
bad_link <- tryCatch({ measure_link("2026-general", "Z"); FALSE }, error = function(e) TRUE)
stopifnot(isTRUE(bad_link))

tbl <- paste(capture.output(chapter_measures_table(filter_measures(proposer = "Citizen Petition"))), collapse = "\n")
stopifnot(
  grepl("| Election | Question | Type | Proposer | Outcome |", tbl, fixed = TRUE),
  grepl("../ballots/2024/question-h/index.qmd", tbl, fixed = TRUE),
  grepl("../ballots/2026/question-i/index.qmd", tbl, fixed = TRUE)
)

# Glossary checks
gl <- read_glossary()
for (term in c("asset-based community development", "ground rent", "restrictive covenant", "redlining", "urban renewal", "tax increment financing")) {
  stopifnot(term %in% gl$term)
}

# Supplemental dataset registry & loader checks: read_datasets() and read_dataset()
ds <- read_datasets()
stopifnot(is.data.frame(ds), all(dataset_columns %in% names(ds)))
local({
  tmp_dir <- tempfile("datasets-test-")
  dir.create(tmp_dir)
  on.exit(unlink(tmp_dir, recursive = TRUE), add = TRUE)
  tmp_csv <- file.path(tmp_dir, "sample.csv")
  tmp_rds <- file.path(tmp_dir, "sample.rds")
  tmp_reg_path <- file.path(tmp_dir, "datasets.csv")
  sample_df <- data.frame(neighborhood = c("Bolton Hill", "Sandtown"), count = c(12L, 34L), stringsAsFactors = FALSE)
  write.csv(sample_df, tmp_csv, row.names = FALSE)
  saveRDS(sample_df, tmp_rds)
  tmp_reg <- data.frame(
    dataset_id = c("tmp-csv", "tmp-rds", "tmp-planned"),
    title = c("Sample CSV", "Sample RDS", "Planned Dataset"),
    chapter = c("01", "02", "03"),
    file_path = c(tmp_csv, tmp_rds, file.path(tmp_dir, "missing.csv")),
    source_id = c("sbe-2026-city-official", "sbe-2026-city-official", "sbe-2026-city-official"),
    unit_of_analysis = c("neighborhood", "neighborhood", "parcel"),
    snapshot_date = c("2026-12-11", "2026-12-11", "2026-12-11"),
    status = c("active", "active", "planned"),
    notes = c("", "", ""),
    stringsAsFactors = FALSE
  )
  write.csv(tmp_reg, tmp_reg_path, row.names = FALSE)
  stopifnot(
    nrow(read_datasets(path = tmp_reg_path)) == 3L,
    nrow(read_datasets(status = "active", path = tmp_reg_path)) == 2L,
    nrow(read_datasets(status = "planned", path = tmp_reg_path)) == 1L
  )
  loaded_csv <- read_dataset("tmp-csv", registry = tmp_reg)
  loaded_rds <- read_dataset("tmp-rds", registry = tmp_reg)
  stopifnot(
    identical(loaded_csv$neighborhood, sample_df$neighborhood),
    identical(as.integer(loaded_csv$count), sample_df$count),
    identical(loaded_rds, sample_df)
  )
  bad_ds_id <- tryCatch({ read_dataset("nonexistent", registry = tmp_reg); FALSE }, error = function(e) TRUE)
  bad_ds_file <- tryCatch({ read_dataset("tmp-planned", registry = tmp_reg); FALSE }, error = function(e) TRUE)
  stopifnot(isTRUE(bad_ds_id), isTRUE(bad_ds_file))
})

# Homepage & public pillar checks: read_chapters(), read_stats(), render_pillar_doors()
chs <- read_chapters()
sts <- read_stats()
stopifnot(nrow(chs) == 5L, nrow(sts) == 3L, all(chs$status == "In draft"))
pillar_html <- paste(capture.output(render_pillar_doors()), collapse = "\n")
stopifnot(
  grepl('class="pillar-grid"', pillar_html, fixed = TRUE),
  grepl('pillar-brick', pillar_html, fixed = TRUE),
  grepl('pillar-teal', pillar_html, fixed = TRUE),
  grepl('pillar-gold', pillar_html, fixed = TRUE),
  !grepl('17 questions|11 articles|48 terms', pillar_html),
  !grepl('style=', pillar_html, fixed = TRUE)
)

message("Publication regression checks passed for ", nrow(m), " measures, ", nrow(gl), " glossary terms, ", nrow(chs), " chapters, and dataset loaders.")
