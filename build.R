# Full site build pipeline:
#   Rscript build.R          -> generate pages, validate data, and run `quarto render`
#   Rscript build.R preview  -> generate pages, validate data, and run `quarto preview`

args <- commandArgs(trailingOnly = TRUE)
mode <- if (length(args) && identical(args[1], "preview")) "preview" else "render"
extra_args <- if (length(args) && identical(args[1], "preview")) args[-1] else args

rscript <- file.path(R.home("bin"), "Rscript")

run_step <- function(label, cmd, cmd_args) {
  message("==> ", label)
  status <- system2(cmd, cmd_args)
  if (!identical(status, 0L)) {
    stop(sprintf("Step failed (%s) with exit code %s", label, status), call. = FALSE)
  }
}

run_step("Building Charter pages", rscript, "scripts/build_charter.R")
run_step("Building measure pages", rscript, "scripts/build_measures.R")
run_step("Validating data", rscript, "scripts/check.R")

quarto <- Sys.which("quarto")
if (!nzchar(quarto)) {
  stop("Quarto CLI was not found on PATH. Install Quarto from https://quarto.org/docs/get-started/", call. = FALSE)
}

run_step(paste("Running quarto", mode), quarto, c(mode, extra_args))
