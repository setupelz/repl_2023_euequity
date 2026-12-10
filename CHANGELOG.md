# Changelog

## v1.2 (draft)

No allocation, budget or emissions value changes. Every CSV and data file the scripts write is byte-identical to v1.1 output. Figures 3 and 4 differ only in where region labels sit.

- Data: the full IIASA SSP Database country file (`SspDb_country_data_2013-06-12.csv`, 93 MB) is removed. Its licence does not allow redistributing a substantial portion of the database. It is replaced by `Data/raw/ssp2_population_2030_2050.csv` (21 KB), which holds the three years and the one population series the code uses (IIASA-WiC POP, SSP2_v9_130115, 2030, 2040, 2050), with attribution in `README.md`.
- Code: `Code/00_make_ssp_extract.R` builds that extract from the full file. `Code/checks/check_ssp_full_file.R` checks the MD5 of the full file, downloaded by hand from the IIASA SSP Explorer into `_local/`.
- Code: `Code/checks/check_ssp_extract_api.py` downloads the same population series from the public IIASA SSP Explorer API (no login) and checks the extract against it.
- Code: the allocation script reads the extract in place of the full file (lines 56 to 57 of `Code/02_allocate_budgets_make_figures.R`).
- Code: `geom_text_repel` in Figures 3 and 4 has a fixed seed, so the two figures are identical from run to run.
- Code: the ratio panels of Figures 5 and 6 keep values that sit on the axis limit (`oob = scales::oob_keep`). On some platforms the EU27 equal per capita ratio from 1990 computes as 1.0000000000000002, which removed the Equality bars from the upper panels of Figure 5.
- Code: both scripts use `here("Data", ...)` throughout; nine calls used lower-case `data`, which fails on Linux.
- Code: the allocation script saves the plot inside Table 19 as `Manuscript/Tables/table19_penalty_functions.png`; earlier versions only printed it.
- Code: `run_all.R` runs the two scripts in order. `Code/checks/check_report_numbers.R` recomputes the report's in-text numbers.
- Layout: scripts are in `Code/`, numbered in run order (`characteristics_r11eu27_19902015.R` is `01_build_indicators.R`, `allocation_r11eu27_19902015.R` is `02_allocate_budgets_make_figures.R`). Inputs are in `Data/raw/`, the derived indicators in `Data/processed/`, and the figures in `Manuscript/Figures/` with names that start with the report's figure number. The v1.1 allocation script is kept in `Code/as_deposited/`.
- Environment: `renv.lock` pins the R packages (ggplot2 3.4.2 and scales 1.2.1, as current in June 2023). `.Rprofile` turns off the renv sandbox, whose copy of the graphics device renders PNG text differently.
- Documentation: `README.md` gives the run order, the script-to-figure map, data sources and licences, and the accounting boundary of the carbon budgets.

## v1.1 (14 June 2023)

https://doi.org/10.5281/zenodo.8035839

- Corrected EU27 definition in `Data/countrygrouping/isorgn.csv`: Poland moved from Rest of Europe to EU27 and Norway from EU27 to Rest of Europe. All indicators, allocations and figures were regenerated. This is the version behind the published report.
- Axis limits of Figures 7 to 10 widened to fit the corrected EU27 totals.
- Figure data written as CSV next to Figures 5, 6, 11 and 12.

## v1.0 (19 May 2023)

https://doi.org/10.5281/zenodo.7949884

Superseded. The EU27 definition counts Norway as a member and Poland as Rest of Europe. For example, the EU27 equal per capita budget from 1990 is 110.8 GtCO2 in v1.0 and 120.5 GtCO2 in v1.1 and the report.
