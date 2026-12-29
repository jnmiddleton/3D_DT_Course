# Code

Scripts of the Cool Center Enschede twin, a heat-stress digital twin of the City neighborhood. They download open data, store it in a PostGIS database, and calculate heat, shade and exposure for today and for two greening plans.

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
| `05_indicators.sql` | Indicators I1, I2, I3 and I6 for every scenario, and the top 10 streets |

## Software

| Software | Version |
| --- | --- |
| Python (Anaconda) | 3.12 |
| PostgreSQL | 17 |
| PostGIS | 3.6.2 |
| QGIS | 3.44.9 |
| Python packages | see `requirements.txt` |

## How to run

1. Create the environment and install the packages:

   ```bat
   conda create -n cooltwin -c conda-forge --override-channels python=3.12 pip
   conda activate cooltwin
   cd final\code
   python -m pip install -r requirements.txt
   ```

2. Create an empty PostgreSQL database named `cooltwin`. The scripts expect user `postgres` with password `postgres`. For another password, set `TWIN_DB` (never write it in a file):

   ```bat
   set TWIN_DB=postgresql+psycopg2://postgres:YOUR_PASSWORD@localhost:5432/cooltwin
   ```

3. Download the heat map tiles and 3DBAG by hand, see [`../data/README.md`](../data/README.md). Put the two heat map tiles in `data/raw/pet_tiles/`, and `3dbag_nl.gpkg.zip` in your Downloads folder.

4. Run the scripts in this order:

   ```bat
   python 01_download.py
   python 01b_clip_pet.py
   python 02_load.py
   ```

5. Run `03_prepare.sql` in the pgAdmin Query Tool, connected to `cooltwin`. It ends with a table of checks:

   | City neighborhood, Enschede | Result | Based on |
   | --- | --- | --- |
   | Street segments (max. 50 m) | 459 | NWB |
   | Total street length | 15.2 km | NWB |
   | Buildings | 583 | BAG |
   | Homes | 2,384 | BAG |
   | Residents aged 65+ (estimate) | 422 | CBS 2024, BAG |
   | Buildings without 3DBAG data | 3 | BAG, 3DBAG |

6. Calculate shade and heat. The two plans are read from `data/processed/scenarios/`:

   ```bat
   python 04_shade_heat.py
   ```

7. Run `05_indicators.sql` in the pgAdmin Query Tool. It ends with the results below.

After a change to a plan, export it to GeoJSON again and repeat steps 6 and 7.

## Main assumptions

All of them are in `config.py`. The limit for a hot street is also written in `05_indicators.sql`.

| Setting | Value | Meaning |
| --- | --- | --- |
| `PET_HOT` | 46 °C | A street is hot from this average: extreme heat stress, level 2 |
| `PET_COOL` | 38 °C | A public place counts as cool below this value |
| `MIN_COOL_AREA` | 200 m² | Smallest patch that counts as a cool place |
| `PET_SHADE_DROP` | 12 °C | How much new shade lowers the feels-like temperature |
| `SUN_TIME` | July 21, 3 p.m. | Moment of the shade calculation |

## Results

| Indicator | Unit | Today | Plan A: 20 trees | Plan B: 10 sails |
| --- | --- | --- | --- | --- |
| I1 – Hot streets | % of street length | 55.6 | 54.8 | 55.2 |
| I2 – Residents aged 65+ on hot streets | people (estimate) | 347 | 347 | 347 |
| I3 – Median distance to a cool place | m | 81 | 81 | 81 |
| I4 – Sidewalk in shade, July 21, 3 p.m. | % | 40.4 | 41.5 | 41.0 |
| I6 – Flat roofs on hot streets | m² | 160,088 | 159,653 | 159,653 |

The numbers can change slightly when the sources are updated.