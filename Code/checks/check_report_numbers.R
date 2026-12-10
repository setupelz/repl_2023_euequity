# Check, not in run_all.R: recomputes the report's in-text numbers and writes every EU27 allocation endpoint.
# Reads:  Code/02_allocate_budgets_make_figures.R (re-sourced, so it rewrites Manuscript/ with identical files), Data/raw/.
# Writes: logs/allocations_all_regions.csv, logs/report_numbers_objects.rds, logs/penaltyfuncplot_table19.png.
# Report: budgets, EU27 allocations and percentages quoted in the text, Table 19 ranges (REPLICATION.md).
# Run from the project root after run_all.R: Rscript Code/checks/check_report_numbers.R > logs/check_report_numbers.log 2>&1
suppressMessages({
  source("Code/02_allocate_budgets_make_figures.R", echo = FALSE, print.eval = FALSE)
})
options(tidylog.display = list())
cat("\n==== REPORT NUMBER CHECKS ====\n")
cat("ggplot2", as.character(packageVersion("ggplot2")), " countrycode", as.character(packageVersion("countrycode")), "\n")

# 1. Budget constants -----------------------------------------------------------
cat("\n[1] Budgets: grcb2020_nz", grcb2020_nz, " grcb1990_nz", grcb1990_nz, " grcb2015_nz", grcb2015_nz, "\n")
gcb <- readxl::read_xlsx(here::here("Data", "raw",
                                    "National_Fossil_Carbon_Emissions_2022v1.0.xlsx"),
                         sheet = "Territorial Emissions", skip = 11)
names(gcb)[1] <- "year"
w <- gcb[gcb$year >= 1990 & gcb$year <= 2019, ]
cat("GCB2022 national file, World fossil CO2 1990-2019:", round(sum(w$World) * 3.664 / 1e3, 1), "GtCO2;",
    "2015-2019:", round(sum(w$World[w$year >= 2015]) * 3.664 / 1e3, 1), "GtCO2\n")
cat("Sum of the 11 regions (code's 'known CO2-FFI', excl. bunkers) 1990-2019:",
    round(sum(emiss_19902015co2$emiss_19902019co2, na.rm = TRUE), 1),
    " 2015-2019:", round(sum(emiss_19902015co2$emiss_20152019co2, na.rm = TRUE), 1), "\n")
print(emiss_19902015co2)

# 2. Table 19 indicator ranges ----------------------------------------------------
cat("\n[2] Indicator ranges (Table 19)\n")
rng <- function(cols) { v <- unlist(indicators[, cols]); round(range(v, na.rm = TRUE), 2) }
cat("Historical cumulative emissions (GtCO2):", rng(grep("^RES_emiss", names(indicators))), "\n")
cat("Historical cumulative per capita (tCO2/cap/yr):", rng(grep("^RES_cmltvcapita", names(indicators))), "\n")
cat("GDP per capita (2017 USD PPP):", rng(grep("^CAP_gdp2017pppcapita", names(indicators))), "\n")
cat("Capital stock per capita (2017 USD PPP):", rng(grep("^CAP_capstock2017pppcapita", names(indicators))), "\n")
for (cc in grep("capita_(1990|2014)$|^RES_", names(indicators), value = TRUE)) {
  cat(sprintf("  %-36s min %12.2f (%s)  max %12.2f (%s)\n", cc,
              min(indicators[[cc]]), indicators$r11eu27[which.min(indicators[[cc]])],
              max(indicators[[cc]]), indicators$r11eu27[which.max(indicators[[cc]])]))
}

# 3. "Four times the population weighted global average" ------------------------
cat("\n[3] Ratio of indicator to 2015-population-weighted global average (Fig. 4 x axis)\n")
for (cc in c("RES_emiss_1850co2_2014", "RES_cmltvcapita_1850co2_2014",
             "CAP_gdp2017pppcapita_2014", "CAP_capstock2017pppcapita_2014")) {
  r <- indicators[[cc]] / weighted.mean(indicators[[cc]], w = indicators$EQL_capita_2015)
  cat(sprintf("  %-32s max %.2f (%s); EU27 %.2f\n", cc, max(r), indicators$r11eu27[which.max(r)],
              r[indicators$r11eu27 == "EU27"]))
}

# 4. Stylised pathways: 2030 reduction vs 1990 ---------------------------------
cat("\n[4] Stylised EU27 pathways\n")
p <- emiss_19902050co2_eu27
e1990 <- p$emiss_co2_nz2050_fill[p$year == 1990]
e2020 <- p$emiss_co2_nz2050_fill[p$year == 2020]
cat("EU27 CO2-FFI 1990:", round(e1990, 3), " 2020:", round(e2020, 3), " 2019:", round(p$emiss_co2_nz2050_fill[p$year == 2019], 3), "Gt\n")
for (v in c("emiss_co2_nz2050_fill", "emiss_co2_nz2040_fill")) {
  e2030 <- p[[v]][p$year == 2030]
  cat(sprintf("  %s: 2030 = %.3f Gt, reduction vs 1990 = %.1f%%; cumulative 1990-2050 = %.1f Gt\n",
              v, e2030, 100 * (1 - e2030 / e1990), max(p[[sub("fill", "fill_cmltv", v)]])))
}
q <- emiss_20152050co2_eu27
cat(sprintf("  from 2015: cumulative to NZ-2050 %.1f Gt, to NZ-2040 %.1f Gt\n",
            max(q$emiss_co2_nz2050_fill_cmltv), max(q$emiss_co2_nz2040_fill_cmltv)))
# Per-capita linear alternative, as the report text words it (not used by the code)
pp <- pop_1990_2050

# 5. EU27 endpoints ------------------------------------------------------------
cat("\n[5] EU27 allocation endpoints (GtCO2 and ratio to global equal per capita)\n")
all <- list(rcb_1990pf2, rcb_1990pf3, rcb_1990cmltvpf2, rcb_1990cmltvpf3,
            rcb_2015pf2, rcb_2015pf3, rcb_2015cmltvpf2, rcb_2015cmltvpf3) |>
  purrr::reduce(rbind) |>
  dplyr::ungroup() |>
  dplyr::left_join(indicatornames, by = "indicator") |>
  dplyr::filter(!is.na(principle)) |>
  dplyr::mutate(ratio = rcb * 1e9 / pop / equalcapita)
eu <- all[all$r11eu27 == "EU27", c("allocation", "pf", "principle", "indicatorfull", "rcb", "ratio")]
eu <- eu[order(eu$allocation, eu$principle, eu$indicatorfull, eu$pf), ]
print(as.data.frame(eu), digits = 4, row.names = FALSE)
readr::write_csv(all, "logs/allocations_all_regions.csv")
cat("\nEU27 range by principle and allocation (min-max across indicators and both functions):\n")
print(as.data.frame(dplyr::summarise(dplyr::group_by(eu, allocation, principle),
                                     min_Gt = round(min(rcb), 1), max_Gt = round(max(rcb), 1),
                                     min_ratio = round(min(ratio), 3), max_ratio = round(max(ratio), 3),
                                     .groups = "drop")), row.names = FALSE)
cat("Known EU27 CO2-FFI 1990-2019:", round(emiss_19902015co2$emiss_19902019co2[emiss_19902015co2$r11eu27 == "EU27"], 1),
    " 2015-2019:", round(emiss_19902015co2$emiss_20152019co2[emiss_19902015co2$r11eu27 == "EU27"], 1), "\n")

# 6. Labels in Figs 7-10 (min and max per principle) ------------------------
cat("\n[6] Labelled min/max indicators in Figs 7-10\n")
for (nm in c("rcb_1990pf2|rcb_1990pf3", "rcb_2015pf2|rcb_2015pf3")) {
  d <- rbind(get(strsplit(nm, "\\|")[[1]][1]), get(strsplit(nm, "\\|")[[1]][2])) |>
    dplyr::ungroup() |> dplyr::filter(r11eu27 == "EU27") |>
    dplyr::left_join(indicatornames, by = "indicator") |> dplyr::filter(!is.na(principle)) |>
    dplyr::group_by(principle) |> dplyr::filter(rcb == min(rcb) | rcb == max(rcb))
  print(as.data.frame(d[, c("principle", "pf", "indicatorfull", "rcb")]), digits = 4, row.names = FALSE)
}

# 7. Table 17 region membership vs isorgn.csv ---------------------------------
cat("\n[7] Region sizes in isorgn.csv\n")
print(table(isorgn$r11eu27))
cat("EU27 members:", paste(sort(isorgn$iso3c[isorgn$r11eu27 == "EU27"]), collapse = ";"), "\n")
cat("REU members:", paste(sort(isorgn$iso3c[isorgn$r11eu27 == "REU"]), collapse = ";"), "\n")
saveRDS(list(indicators = indicators, all = all, pop_1990_2050 = pop_1990_2050,
             emiss_19902015co2 = emiss_19902015co2), "logs/report_numbers_objects.rds")

# 8. Table 19 inset: penaltyfuncplot is printed by the deposit script but never saved
ggplot2::ggsave("logs/penaltyfuncplot_table19.png", penaltyfuncplot, width = 4.65, height = 3.25, dpi = 100)
cat("\n[8] saved logs/penaltyfuncplot_table19.png\n")
