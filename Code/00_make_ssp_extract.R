# Optional input step, not in run_all.R: rebuilds the shipped SSP2 population extract.
# Reads:  _local/SspDb_country_data_2013-06-12.csv (full SSP Database file; needs a login, not shipped).
# Writes: Data/raw/ssp2_population_2030_2050.csv (byte-identical to the shipped file).
# Report: population projections used in Figs. 5 to 12.
#
# Build the SSP2 population extract used by the allocation script ---------------
#
# Source: IIASA SSP Database, country data, 2013-06-12 vintage
# (SspDb_country_data_2013-06-12.csv). Model IIASA-WiC POP, scenario
# SSP2_v9_130115, variable Population (million), years 2030, 2040, 2050.
# Citation: KC, S. and Lutz, W. (2017). The human core of the shared socioeconomic
# pathways: Population scenarios by age, sex and level of education for all
# countries to 2100. Global Environmental Change 42, 181-192.
# https://doi.org/10.1016/j.gloenvcha.2014.06.004
# Data: IIASA SSP Database, https://tntcat.iiasa.ac.at/SspDb (now
# https://data.ece.iiasa.ac.at/ssp), used under its terms of use.
#
# Needs the full file in _local/ (see Code/checks/check_ssp_full_file.R).
# Values are copied as text, so the extract parses to the same numbers as the full file.
#
# Run from the project root: Rscript Code/00_make_ssp_extract.R

library(readr)
library(dplyr)

full <- read_csv(file.path("_local", "SspDb_country_data_2013-06-12.csv"),
                 col_types = cols(.default = col_character()))

extract <- full %>%
  filter(MODEL == "IIASA-WiC POP", SCENARIO == "SSP2_v9_130115",
         VARIABLE == "Population") %>%
  select(MODEL, SCENARIO, REGION, VARIABLE, UNIT, `2030`, `2040`, `2050`)

write_csv(extract, file.path("Data", "raw",
                             "ssp2_population_2030_2050.csv"), na = "")
cat("Wrote", nrow(extract), "rows\n")
