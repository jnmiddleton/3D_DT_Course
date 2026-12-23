"""Every setting and every assumption of the twin, in one place."""
import os
from pathlib import Path

FINAL = Path(__file__).resolve().parents[1]
RAW = FINAL / "data" / "raw"
PROCESSED = FINAL / "data" / "processed"

DB_URL = os.environ.get(
    "TWIN_DB", "postgresql+psycopg2://postgres:postgres@localhost:5432/cooltwin")