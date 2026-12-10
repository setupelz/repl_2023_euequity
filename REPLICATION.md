# Replication notes

Pelz, S., Rogelj, J. and Riahi, K. (2023). Evaluating equity in European climate change mitigation pathways for the EU Scientific Advisory Board on Climate Change. International Institute for Applied Systems Analysis, Laxenburg. https://pure.iiasa.ac.at/18830. Code and data: https://doi.org/10.5281/zenodo.7949883.

The repository has been audited and updated since publication. The following minor changes were identified.

The archive was rerun against the report PDF on IIASA PURE. The GitHub repository `iiasa/EUEquityReport_Replication` and Zenodo version 1.1 (https://doi.org/10.5281/zenodo.8035839) hold the same files. Every allocation the code produces, all ten code-generated figures (Figures 3 to 12) and the plot in Table 19 were compared with the archived output and the report. The items below concern text that describes the method differently from the code, figure labels, and the earlier Zenodo version 1.0. `README.md` now states the accounting boundary of the carbon budgets (item 6).

## Text and labels

**1. Figures 7 to 10 and the section before them:** the stylised EU27 emission trajectories are linear in total emissions. The text describes these trajectories as "a linear reduction in per capita annual emissions from 2020". The code draws total EU27 CO2-FFI emissions in a straight line from their 2020 value (2.62 GtCO2) to zero in 2050 or 2040. The resulting 2030 reductions from 1990 are 54.8% and 66.1%, which the text rounds to 55% and 65%.

**2. Figure 4:** the y-axis label ("Ratio of allocated PC budget to global EPC budget") and the caption ("regional per capita allocations of RCB2015") describe equal per capita allocation. The figure plots cumulative per capita allocations for 2015 to 2050, relative to the equal cumulative per capita budget. The two differ slightly: for the EU27 under F(x)=1/x and cumulative CO2 1850 to 2014, the ratio is 0.208 on a cumulative per capita basis against 0.221 on a per capita basis.

**3. Table 19, indicative ranges:** two upper bounds match no region. Historical cumulative emissions run from 11 to 416 GtCO2 across the eleven regions, against "10-600" in the table. Capital stock per capita runs from 2,952 to 221,160 USD PPP, against "3000-253000". The other two ranges agree with the data.

**4. Figure 3:** the y-axis label reads "Rato" for "Ratio".

## Earlier Zenodo version

**5. Zenodo version 1.0 (https://doi.org/10.5281/zenodo.7949884) gives different EU27 values from the report.**

Version 1.0, released 19 May 2023, counts Norway as an EU27 member and Poland as Rest of Europe. Version 1.1 (14 June 2023) places both countries as the report and its Table 17 do. A reader who cites or runs version 1.0 gets a different EU27:

| EU27 value | Version 1.0 | Version 1.1 and the report |
| --- | --- | --- |
| Population 1990 | 384.7 million | 418.5 million |
| Equal per capita budget from 1990 | 110.8 GtCO2 | 120.5 GtCO2 |
| Equal cumulative per capita budget 1990 to 2050 | 84.2 GtCO2 | 90.7 GtCO2 |
| Equal per capita budget from 2015 | 38.8 GtCO2 | 42.0 GtCO2 |
| Known CO2-FFI emissions 1990 to 2019 | 96.0 GtCO2 | 104.9 GtCO2 |

The concept DOI cited in the report (10.5281/zenodo.7949883) resolves to version 1.1.

## Notes on method

**6. The global budgets include land-use CO2, while the regional comparisons and the responsibility indicators do not.** The remaining budget of 500 GtCO2 from 2020 (IPCC AR6 WGI, Table SPM.2) covers all anthropogenic CO2. The additions for 1990 to 2019 (1,030 GtCO2) and 2015 to 2019 (204 GtCO2) exceed world fossil CO2 for the same years in the Global Carbon Budget 2022 national file (879 and 181 GtCO2) by 151 and 23 GtCO2. This is consistent with their including land-use change. The source table for the two additions is not in the archive, so this was not confirmed. The regional "known CO2-FFI" emissions shown against each allocation are fossil and cement only and exclude international bunkers. The eleven regions sum to 851.5 GtCO2 for 1990 to 2019. The allocated budgets therefore leave room for land-use emissions and bunkers that the comparison lines do not count. This is a choice of accounting boundary, and the report states the exclusion of land-use emissions for the historical indicators only.

**7. Two vintages of the Global Carbon Budget.** The 1,030 and 204 GtCO2 additions are cited to Global Carbon Budget 2021 (Friedlingstein et al., 2022, ESSD 14, 1917 to 2005) and are typed into the code. The regional emissions come from the Global Carbon Budget 2022 national file. The archive does not contain the 2021 global file, so the two additions were not recomputed.

**8. The stylised trajectories start from 2020.** EU27 emissions in 2020 (2.62 GtCO2) were lower than in 2019 (2.91 GtCO2). Starting the straight line from the 2019 level would add about 4.4 GtCO2 to cumulative emissions on the trajectory to net zero in 2050, and 3.0 GtCO2 on the one to 2040.

**9. Population between 1990 and 2014** in the cumulative per capita allocations is a straight line between the 1990 and 2015 values, while the archive also holds annual historical population. The effect is small: the EU27 equal cumulative per capita budget from 1990 is 90.73 GtCO2 as published and 90.79 GtCO2 with annual population.

**10. Consumption-based emissions do not cover every country.** The Global Carbon Budget gives consumption emissions for countries holding 61% of the 2014 population of Middle East and North Africa and 77% of Sub-Saharan Africa, and for all of the EU27. The consumption indicators sum the covered countries and divide the per capita version by the full regional population, so consumption responsibility in those two regions is understated. Through the inverse weighting this enlarges their allocations and slightly reduces every other region's, the EU27 included. The size of the effect was not computed.

**11. Kosovo** is dropped from the historical fossil emissions because its name in the Global Carbon Budget file has no ISO code match. Its fossil CO2 from 1850 to 2014 is 0.055 GtCO2, so this has no visible effect.

## Changes made to run the archive

These fix the software environment, the data licence and two plotting details. No analysis logic was changed. Every CSV and data file the scripts write is byte-identical to the version 1.1 output.

- `Code/02_allocate_budgets_make_figures.R`, lines 527 and 582: the upper ratio panels of Figures 5 and 6 use `scale_y_continuous(limits = c(0,1))`. On Apple Silicon, probably because R there has no extended-precision arithmetic, the EU27 equal per capita ratio from 1990 computes as 1.0000000000000002, and the two Equality bars in the upper panels of Figure 5 disappear. `oob = scales::oob_keep` keeps them. This is a platform fix, accepted by the authors.
- Lines 359 and 402: `geom_text_repel` now has a fixed seed. Without one, the region labels in Figures 3 and 4 moved on every run, so the two image files differed from run to run while their content did not.
- The full IIASA SSP Database file (93 MB) is replaced by the 21 KB extract the code uses (SSP2 population for 2030, 2040 and 2050), because the database licence does not allow redistributing a substantial portion of it. The code reads the extract at lines 56 to 57. `Code/00_make_ssp_extract.R` builds the extract, and `Code/checks/check_ssp_full_file.R` checks the full file, downloaded by hand from the IIASA SSP Explorer. All results are unchanged.
- Both scripts read every input from `Data/raw/` and `Data/processed/`. Nine calls used `here("data", ...)` and the rest `here("Data", ...)`, which does not resolve on a case-sensitive file system such as Linux; all now use `Data`.
- `run_all.R` runs the two scripts in order.
- `.Rprofile` turns off renv's package sandbox, whose copy of the graphics device writes PNG files with shifted text.
- Package versions are pinned in `renv.lock`, with ggplot2 3.4.2 and scales 1.2.1 as current in June 2023. Every number reproduces identically with ggplot2 3.5.1 and with countrycode 1.4.0, 1.5.0 and 1.6.0. The older ggplot2 brings Figures 3 and 4 closest to the report.

The deposited version 1.1 script is kept as `Code/as_deposited/allocation_r11eu27_19902015.R.txt`. The full list of changes is in `CHANGELOG.md`.
