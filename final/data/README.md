# Data Sources

Every dataset used in the Cool Center Enschede twin. Downloads are in [`raw/`](raw), own designs and results are in [`processed/`](processed). All files in `raw/` are open data that may be shared. Credits and attributions are provided in section 6.


## 1. Datasets in use

| Dataset | Description | Provider | Open source or proprietary | License | Link or location | Date accessed |
| --- | --- | --- | --- | --- | --- | --- |
| CBS Wijken en buurten 2024 | Neighborhood borders, residents, share of residents aged 65+ | CBS, via PDOK | Open | CC BY 4.0 | [PDOK API](https://api.pdok.nl/cbs/wijken-en-buurten-2024/ogc/v1) | 2026-12-26 |
| BAG | Building outlines and addresses, with their use | Kadaster, via PDOK | Open | Public Domain Mark 1.0 | [PDOK API](https://api.pdok.nl/kadaster/bag/ogc/v2) | 2026-12-26 |
| BGT | Streets, sidewalks, green areas and water | Kadaster, via PDOK | Open | CC0 1.0 | [PDOK API](https://api.pdok.nl/lv/bgt/ogc/v1) | 2026-12-26 |
| NWB Wegen | Street centerlines with street names | Rijkswaterstaat, via PDOK | Open | CC0 1.0 | [PDOK WFS](https://service.pdok.nl/rws/nationaal-wegenbestand-wegen/wfs/v1_0?request=GetCapabilities&service=WFS) | 2026-12-26 |
| AHN, DSM and DTM 0.5 m | Height of the surface (with buildings and trees) and of the ground | AHN, via PDOK | Open | CC0 1.0 | [PDOK WCS](https://service.pdok.nl/rws/ahn/wcs/v1_0?service=WCS&request=GetCapabilities) | 2026-12-26 |
| Gevoelstemperatuur 2022 (heat map) | Feels-like temperature (PET) on a hot summer afternoon, 2 m cells, whole °C | Climate Adaptation Services (CAS), modeled by Nelen & Schuurmans | Open | CC BY 4.0 | [Klimaateffectatlas, on request](https://www.klimaateffectatlas.nl/nl/data-opvragen): folder `Gevoelstemperatuur2022_Raster`, tiles 44 and 50 | 2026-12-24 |
| 3DBAG | Building heights and flat roof area | 3DBAG (TU Delft and 3DGI) | Open | CC BY 4.0 | [3dbag.nl](https://3dbag.nl/en/download): GeoPackage of the Netherlands | 2026-12-24 |
| Aerial photo of Enschede, 30 cm | Winter photo of the northern part of the study area, to check the places for trees and shade sails | University of Twente / ITC (course data) | Restricted | Not shared | Available on request from the course coordinator | 2026-12-24 |

## 2. Files in `raw/`

Indicators: **I1** hot streets, **I2** older residents on hot streets, **I3** distance to a cool place, **I4** sidewalk in shade, **I6** flat roofs for greening.

| File | Dataset | Contents | Used for | Indicator |
| --- | --- | --- | --- | --- |
| [`buurten.gpkg`](raw/buurten.gpkg) | CBS | 29 neighborhoods in and around the center | Study area (_City_, `BU01530000`), residents aged 65+ | I2 |
| [`pand.gpkg`](raw/pand.gpkg) | BAG | 7,674 buildings | Building outlines | I1–I4, I6 |
| [`verblijfsobject.gpkg`](raw/verblijfsobject.gpkg) | BAG | 16,180 addresses | Number of homes per building | I2, I3 |
| [`wegdeel.gpkg`](raw/wegdeel.gpkg) | BGT | 5,224 road surfaces | Street and sidewalk surfaces | I1, I3, I4 |
| [`begroeidterreindeel.gpkg`](raw/begroeidterreindeel.gpkg) | BGT | 3,454 green areas | Cool places | I3 |
| [`waterdeel.gpkg`](raw/waterdeel.gpkg) | BGT | 21 water areas | Cool places | I3 |
| [`nwb.gpkg`](raw/nwb.gpkg) | NWB | 1,153 street lines | Street segments of at most 50 m, with names | I1, I2 |
| [`dsm_05m.tif`](raw/dsm_05m.tif) | AHN | Surface height, 2 × 2 km, 0.5 m cells | Shadows of buildings and trees | I4 |
| [`dtm_05m.tif`](raw/dtm_05m.tif) | AHN | Ground height, 2 × 2 km, 0.5 m cells | Shadows of buildings and trees | I4 |
| [`pet_tiles/`](raw/pet_tiles) | Gevoelstemperatuur 2022 | Original national tiles 44 and 50, each 35 × 35 km | Source of `pet.tif` | – |
| [`pet.tif`](raw/pet.tif) | Gevoelstemperatuur 2022 | Heat map of the study area, 2 × 2 km, 2 m cells | Heat per street, and which public places are cool | I1, I2, I3 |
| [`3dbag/3dbag_clip.gpkg`](raw/3dbag/3dbag_clip.gpkg) | 3DBAG | 11,350 buildings in the same 2 × 2 km | Building height and flat roof area | I6 |

All files use EPSG:28992 (RD New). They cover the study area plus a margin of at least 400 m, so that cool places and shadows just outside the border are included.

## 3. Changes to the data

Most files in `raw/` are the data as the source delivers it for this area. These are the exceptions:

| File | Change | Script |
| --- | --- | --- |
| `wegdeel.gpkg`, `begroeidterreindeel.gpkg`, `waterdeel.gpkg` | Objects with an end date (`eind_registratie`) are removed, because they no longer exist | `01_download.py` |
| `dsm_05m.tif`, `dtm_05m.tif` | Joined from downloads of 500 × 500 m | `01_download.py` |
| `pet.tif` | Cut from tiles 44 and 50, because the study area lies on their border | `01b_clip_pet.py` |
| `3dbag_clip.gpkg` | Cut from the national file. Only the ID, heights and flat roof area are kept. | `01b_clip_pet.py` |

When the data is loaded into the database (`02_load.py`), buildings that are demolished, never built, wrongly registered or under construction are left out. That is 93 buildings in the study area.

## 4. Own data in `processed/`

| File | Description | Made with | License |
| --- | --- | --- | --- |
| `tree_zones.gpkg` | 146 places (3.5 ha) where a tree fits: hot (46 °C or more), on a sidewalk, about 3.5 m or more from a building | QGIS | CC BY 4.0 |
| `scenarios/plan_a.gpkg`, `plan_a.geojson` | Plan A: 20 trees, 8 m high, crown radius 3 m | QGIS and Python | CC BY 4.0 |
| `scenarios/plan_b.gpkg`, `plan_b.geojson` | Plan B: 10 shade sails of 6 × 6 m, 4 m high | QGIS and Python | CC BY 4.0 |
| `shade_today.tif`, `shade_plan_a.tif`, `shade_plan_b.tif` | Shade on July 21 at 3 p.m. (1 = shade, 0 = sun), 0.5 m cells | `04_shade_heat.py` | CC BY 4.0 |

## 5. Known limitations

- **Residents aged 65+** are an estimate: CBS gives one percentage for the whole neighborhood, spread evenly over its homes.
- **The heat map** has no values on buildings and water, so water cannot count as a cool place.
- **The height data** was measured from the air, so objects such as parked cars also cast a shadow in the model.
- **Streets on the border** of the neighborhood are only partly included, because the border runs along the middle of the ring roads.

## 6. Attribution

- Klimaateffectatlas, 2026 (CC BY 4.0)
- CBS and Kadaster, Wijken en buurten 2024, via PDOK (CC BY 4.0)
- 3DBAG by tudelft3d and 3DGI (CC BY 4.0)