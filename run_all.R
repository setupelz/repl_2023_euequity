# Regenerates every code-based figure of the report and the derived data behind them.
# Usage, from the project root: Rscript run_all.R   (about 25 seconds)
# Outputs: Data/processed/ (derived indicators and population), Manuscript/Figures/ and
# Manuscript/Tables/ (see README.md for the script-to-output table). Each script runs in its
# own R process, as `Rscript <script>`, and writes its own log to logs/.

dir.create("logs", showWarnings = FALSE)
for (d in c("Data/processed/unused", "Manuscript/Figures", "Manuscript/Tables"))
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
cat("R:", R.version.string, "\n")

run_script <- function(script) {
  log_file <- file.path("logs", paste0(tools::file_path_sans_ext(basename(script)), ".log"))
  cat("==>", script, "(log:", log_file, ")\n")
  t0 <- Sys.time()
  status <- system2(file.path(R.home("bin"), "Rscript"), script, stdout = log_file, stderr = log_file)
  if (!identical(status, 0L)) stop(script, " failed with status ", status, "; see ", log_file)
  cat("   done in", format(round(Sys.time() - t0, 1)), "\n")
}

# 1. Indicators by region (Tables 18 and 19): writes Data/processed/indicators_r11eu27.csv,
#    popr11eu271850.csv and appendix_missingindicators_r11eu27.xlsx.
run_script("Code/01_build_indicators.R")

# 2. Allocations, Figures 3 to 12 and the Table 19 plot (reads the files step 1 writes).
#    The ggsave() calls save last_plot(), so the script must run at top level as here.
run_script("Code/02_allocate_budgets_make_figures.R")

# 3. Figures 3 and 4 differ from the published files only in where the region labels sit
#    (REPLICATION.md): step 2 writes them as _updated, and the version 1.1 files, from which the
#    report took them, are copied next to them as _as_published.
invisible(file.copy(list.files(file.path("Data", "raw", "published"), full.names = TRUE),
                    file.path("Manuscript", "Figures"), overwrite = TRUE))

# Rscript writes Rplots.pdf when step 2 prints a plot with no open device; it is not an output.
unlink("Rplots.pdf")
cat("All outputs written. Package versions are pinned in renv.lock.\n")
