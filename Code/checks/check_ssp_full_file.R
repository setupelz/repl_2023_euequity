# Check the full IIASA SSP Database country file (2013-06-12 vintage) ---------
#
# Only needed to rebuild Data/raw/ssp2_population_2030_2050.csv
# with Code/00_make_ssp_extract.R. The analysis itself reads the extract.
#
# The SSP Database licence does not allow redistributing a substantial portion of
# the database, so the full file is not part of this archive. Its official source
# is the IIASA SSP Database (formerly https://tntcat.iiasa.ac.at/SspDb, which now
# redirects to the SSP Explorer, https://ssp.apps.ece.iiasa.ac.at). Downloads there
# require a free login, so this script cannot fetch the file itself:
#   1. Register and log in at https://ssp.apps.ece.iiasa.ac.at
#   2. On the Downloads page, download the country data file of the 2013-06-12
#      release (SspDb_country_data_2013-06-12.csv), under the SSP Database terms.
#      Whether the Explorer still lists this vintage was not checked (the page
#      needs a login); if it does not, ask the SSP Database team at IIASA.
#   3. Unzip it to _local/SspDb_country_data_2013-06-12.csv in the project root.
#   4. Run this script; it checks the file's MD5.
# The extract uses model IIASA-WiC POP, scenario SSP2_v9_130115, variable Population.
# A later file holds the same series only if this MD5 check passes, or if
# Code/00_make_ssp_extract.R rebuilds the extract byte-identically from it.
#
# To check the extract against its public source without a login, use
# Code/checks/check_ssp_extract_api.py instead (same series, public SSP Explorer API).
#
# Run from the project root: Rscript Code/checks/check_ssp_full_file.R

dest_dir <- "_local"
dest <- file.path(dest_dir, "SspDb_country_data_2013-06-12.csv")
expected_md5 <- "d348c9bb1f1dbd6f5de0d66acae31fc1"  # file with LF line endings

dir.create(dest_dir, showWarnings = FALSE)
if (!file.exists(dest)) {
  stop("Missing ", dest, ". Download SspDb_country_data_2013-06-12.csv from the ",
       "IIASA SSP Explorer (https://ssp.apps.ece.iiasa.ac.at, login required) and ",
       "save it there; see the header of this script.", call. = FALSE)
}

# Fallback, not used by default: the v1.1 release of this archive on Zenodo
# (https://doi.org/10.5281/zenodo.8035839, 46 MB) contains the file. This works
# only while that record stays open; it may be restricted because of the SSP
# Database licence. Uncomment to use.
# zip_url <- paste0("https://zenodo.org/api/records/8035839/files/",
#                   "iiasa/EUEquityReport_Replication-v1.1.zip/content")
# zip_file <- tempfile(fileext = ".zip")
# options(timeout = max(600, getOption("timeout")))
# utils::download.file(zip_url, zip_file, mode = "wb")
# inner <- grep("SspDb_country_data_2013-06-12\\.csv$",
#               utils::unzip(zip_file, list = TRUE)$Name, value = TRUE)
# utils::unzip(zip_file, files = inner, exdir = tempdir(), junkpaths = TRUE)
# file.copy(file.path(tempdir(), basename(inner)), dest)
# unlink(zip_file)

# Compare without carriage returns, so a Windows (CRLF) copy also passes
txt <- readBin(dest, "raw", file.info(dest)$size)
txt <- txt[txt != as.raw(13)]
tmp <- tempfile(); writeBin(txt, tmp)
got <- unname(tools::md5sum(tmp))
if (got != expected_md5) stop("MD5 mismatch for ", dest, ": ", got)
cat("OK:", dest, "md5 (LF)", got, "\n")
