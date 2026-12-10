# /// script
# requires-python = ">=3.11"
# dependencies = ["pyam-iamc==4.1.0", "ixmp4==0.17.0", "country_converter==1.3.2", "pandas==2.3.3"]
# ///
"""Download the SSP2 population projection from the public IIASA SSP Explorer API.

No login needed. Fetches model "IIASA-WiC POP 2013", scenario "SSP2 (2013)",
variable Population from the public ixmp4 platform "ssp"
(https://ssp.apps.ece.iiasa.ac.at), keeps 2030, 2040 and 2050 for the 193
countries, writes _local/ssp2_population_2030_2050_api.csv in the layout of the
shipped extract, and compares it with
Data/raw/ssp2_population_2030_2050.csv.

This series is the one in the 2013-06-12 SSP Database file (IIASA-WiC POP,
SSP2_v9_130115). All 193 countries and three years agree with
the shipped extract to a relative difference below 1e-14 (floating-point
rounding in the database export). The byte-identical rebuild of the extract goes
through the full 2013 file instead (Code/checks/check_ssp_full_file.R, Code/00_make_ssp_extract.R).

Run from the project root: uv run Code/checks/check_ssp_extract_api.py
"""

import sys
from pathlib import Path

import country_converter as coco
import pandas as pd
import pyam

ROOT = Path(__file__).resolve().parents[2]
SHIPPED = ROOT / "Data" / "raw" / "ssp2_population_2030_2050.csv"
OUT = ROOT / "_local" / "ssp2_population_2030_2050_api.csv"
YEARS = [2030, 2040, 2050]
REL_TOL = 1e-12

df = pyam.read_iiasa("ssp", model="IIASA-WiC POP 2013", scenario="SSP2 (2013)",
                     variable="Population")
ts = df.filter(year=YEARS).timeseries().reset_index()
ts = ts[~ts["region"].str.contains(r"\(R5\)|^World$")].copy()
ts["REGION"] = coco.convert(ts["region"].tolist(), to="ISO3", not_found=None)
if ts["REGION"].isna().any() or ts["REGION"].duplicated().any():
    sys.exit(f"Country-name mapping failed: {ts.loc[ts['REGION'].isna(), 'region'].tolist()}")

out = pd.DataFrame({"MODEL": "IIASA-WiC POP", "SCENARIO": "SSP2_v9_130115",
                    "REGION": ts["REGION"], "VARIABLE": "Population", "UNIT": "million"})
for y in YEARS:
    out[str(y)] = ts[y].to_numpy()
OUT.parent.mkdir(exist_ok=True)
out.to_csv(OUT, index=False, float_format="%.17g")
print(f"Wrote {len(out)} countries to {OUT.relative_to(ROOT)}")

shipped = pd.read_csv(SHIPPED)
m = shipped.merge(out, on="REGION", how="outer", suffixes=("_shipped", "_api"), indicator=True)
if (m["_merge"] != "both").any():
    sys.exit(f"Country sets differ: {m.loc[m['_merge'] != 'both', 'REGION'].tolist()}")
worst = max(((m[f"{y}_api"] - m[f"{y}_shipped"]).abs() / m[f"{y}_shipped"]).max() for y in map(str, YEARS))
print(f"Largest relative difference from the shipped extract: {worst:.2e}")
if worst > REL_TOL:
    sys.exit(f"Differs from the shipped extract by more than {REL_TOL}")
print("OK: matches the shipped extract")
