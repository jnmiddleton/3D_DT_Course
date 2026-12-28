"""Every setting and every assumption of the twin, in one place."""


import os
from pathlib import Path


FINAL = Path(__file__).resolve().parents[1]
RAW = FINAL / "data" / "raw"
PROCESSED = FINAL / "data" / "processed"


DB_URL = os.environ.get(
    "TWIN_DB", "postgresql+psycopg2://postgres:postgres@localhost:5432/cooltwin")


AOI_CODE = "BU01530000" # CBS buurt "City", Enschede
SEARCH_BBOX = (6.870, 52.205, 6.915, 52.235)  # lon/lat box around the center
MARGIN = 400 # m of extra data around the AOI (cool places, shadows)


SCENARIOS = PROCESSED / "scenarios"
PET_HOT = 46.0 # deg C, street average: extreme heat stress level 2
PET_COOL = 38.0 # deg C, below this a public place counts as cool
MIN_COOL_AREA = 200 # m^2, smallest patch that counts as a cool place
CANOPY_MIN = 2.5 # m above ground: higher and not a building = shade giver
PET_SHADE_DROP = 12.0 # °C PET drop in new shade (assumption, see ANSWERS.md)
SUN_TIME = "2026-07-21 15:00" # local time, Europe/Amsterdam
SCENARIO_NAMES = ["today", "plan_a", "plan_b"]