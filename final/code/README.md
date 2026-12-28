# Code

Scripts of the Cool Center Enschede twin, a heat-stress digital twin of the City neighborhood. They download open data, cut it to the study area and store it in a PostGIS database.

## Files

| File | What it does |
| --- | --- |
| `requirements.txt` | Python packages |
| `config.py` | All settings and assumptions |
| `01_download.py` | Downloads open data to `data/raw/` |
| `01b_clip_pet.py` | Cuts the heat map and 3DBAG to the study area |
| `02_load.py` | Loads the data into PostGIS (schema `raw`) and leaves out buildings that are not standing |
| `03_prepare.sql` | Makes street segments and buildings (schema `twin`) |
| `04_shade_heat.py` | Shade and heat for today, Plan A and Plan B |

## Software

| Software | Version |
| --- | --- |
| Python (Anaconda) | 3.12 |
| PostgreSQL | 17 |
| PostGIS | 3.6.2 |
| Python packages | see `requirements.txt` |

