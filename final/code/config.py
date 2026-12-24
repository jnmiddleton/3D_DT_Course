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