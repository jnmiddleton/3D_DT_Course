# Midterm Assignment – Answer Sheet

**Student name:** Jessica Middleton
**Date:** 16 December 2026

## Preparation: existing Digital Twins

### Example 1: Strassenlärm 4D – street-noise twin of Zürich

**Link for access:** [https://3d.stzh.ch/appl/3d/strassenlaerm4d_public/](https://3d.stzh.ch/appl/3d/strassenlaerm4d_public/)

| Question | Answer |
| --- | --- |
| What is the goal of the Digital Twin? | Show road-noise exposure of individual buildings, and even single floors, in Zürich, and how measures such as Tempo 30 reduce it. |
| What questions can it answer? | Where are noise limit values exceeded by day or night? How does noise change after Tempo 30 is introduced? |
| What is positive? | Building and floor level detail; traffic-light colors against legal limits; a Tempo 30 scenario to compare with today; publicly accessible, with the data available as Open Government Data. |
| What would you have done differently? | I would add live noise sensors and show how many residents are affected per building. |
| Who are the target audience and stakeholders? | City traffic and environmental-health departments, urban planners, residents and property owners. |
| How are outcomes measured? | Noise level in dB at the facade compared with the legal limit value, for about 4,500 street sections; a city-wide road-noise index (0 = nobody exposed above the limit). |

### Example 2: Lozenets 3D city model – pilot of the Sofia digital twin

**Link for access:** [https://city.gate-ai.eu/Cesiumjs/Apps/Lozenets.html](https://city.gate-ai.eu/Cesiumjs/Apps/Lozenets.html)

| Question | Answer |
| --- | --- |
| What is the goal of the Digital Twin? | First step of a city digital twin for Sofia (GATE Institute with Sofia Municipality): a 3D model of the Lozenets district, linked to an urban living lab. |
| What questions can it answer? | How tall are the buildings? What are they used for (housing, education, business, etc.)? Where do shadows fall? |
| What is positive? | Simple, open web viewer built on CesiumJS and 3D Tiles (the same stack as my twin); buildings can be coloured by height or use; shadow toggle. |
| What would you have done differently? | The living lab measures air quality, weather, noise and pedestrian flows, but the public viewer shows none of it. I would add these live layers and build the viewer around a clear user question. |
| Who are the target audience and stakeholders? | Sofia Municipality, researchers, residents of Lozenets. |
| How are outcomes measured? | Not shown in the viewer; the living lab records sensor measurements (air quality, noise, pedestrian counts). |

## 1. Decision Making

### 1.1 Your study case

**Study case:** Enschede city center (CBS district *Centrum*; exact boundary from the CBS Wijk- en buurtkaart). Why this area:

- it is the most paved part of Enschede, so the urban heat-island effect is strongest;
- many residents, including older people, live in apartments above stores and have few green places nearby;
- its squares and shopping streets are public space the municipality controls, so trees, shade sails and green roofs are realistic measures here;
- all key data are open here, and the area is small enough for 9 weeks.


**What is your Digital Twin goal?**

Help the Municipality of Enschede decide*where heat-reducing measures help the most vulnerable residents, and show the live heat situation during a heat wave so that warnings/relief efforts can be properly targetted.

**Main question:** *Where in Enschede city center are vulnerable residents most exposed to heat stress, and where would new shade and greenery cool them the most?*


**What questions can your Digital Twin answer?**

- Which streets reach strong heat stress (PET > 35 °C) on a hot afternoon, and how many residents aged 65+ live next to them?
- How far must residents walk to the nearest cool place (PET < 35 °C)?
- If we plant trees or add shade sails on a chosen street, how much more sidewalk is shaded and how many exposed residents benefit?
- Which flat roofs on hot streets could become green roofs?
- How hot is it now, and has the 27 °C heat-plan temperature been reached?


**Who are your target audience and stakeholders?**

Add one row for each stakeholder.

| Stakeholder | Who are they? | What would make them happy? | What do they demand from a Digital Twin? | Geoinformation literacy (low / medium / high) | Domain knowledge of the theme (low / medium / high) |
| --- | --- | --- | --- | --- | --- |
| _Name_ | _Your answer here._ | _Your answer here._ | _Your answer here._ | _Level and short reason_ | _Level and short reason_ |
| Municipality – climate adaptation team (**primary user**) | Advisers writing the local heat plan and choosing where to add greenery | A ranked, defensible list of locations to present to the council | Heat and exposure numbers per street, "what if" scenarios, exports for reports | Medium: they use map viewers daily but do not run GIS analyses themselves | High: climate adaptation and heat stress are their daily work |
| GGD Twente (secondary user) | Regional public-health service that warns vulnerable groups during heat waves | Knowing where elderly residents and hot streets coincide, and when to act | Counts of exposed elderly residents per neighborhood, a live heat alarm | Low–medium: they work with dashboards and simple maps, not 3D or GIS tools | High for health effects of heat, medium for urban design and greening |
| Municipality – public space team | Team managing trees, street furniture and sidewalks | Measures that fit the available space, underground cables and maintenance budgets | A layer of proposed trees and shade sails they can check against their own plans | Medium: they use GIS layers of assets but are not analysts | High for public space and trees, low for heat stress |

**Summary of the user requirements: what are the expected outcomes and measurements?**

_Note_: this is not related to the performance of the Digital Twin nor to the quality of your work. Think of what are the users expectations and what are the things they want to see in the Digital Twin.

The climate adaptation team wants to know three things for every street and building in the city center: **how hot it gets** on a hot summer afternoon, **who lives there** (especially people aged 65 and older, who are most at risk from heat), and **how far people have to walk to a cooler place**. They also want to pilot novel solution-oriented ideas, such as planting trees or adding shade sails, and see how much difference they make before spending money. GGD Twente wants to know where older residents live on hot streets** and when a heat wave starts**, so it can warn the right people at the right time.

To decide what the twin needs, I worked backwards from the main question to measurements that answer it, and then to the tools that show those measurements, following the approach of Cárdenas-León et al. (2026a). The measurements are my own choice, based on what the users need and what open Dutch data is available:

- **I1 – Hot streets:** the share of streets where the "feels-like" temperature (PET) goes above 35 °C on a hot afternoon, the level at which heat becomes a strong health risk.
- **I2 – Older residents on hot streets:** the estimated number of people aged 65+ living next to those hot streets.
- **I3 – Distance to a cool place:** how far each home is from the nearest park, square or water where it stays below 35 °C.
- **I4 – Shaded sidewalks:** the share of sidewalk in shade at 3 p.m. on a hot summer day.
- **I5 – Current temperature:** the live air temperature, and whether it reaches 27 °C, the temperature used by the National Heat Plan.
- **I6 – Green-roof potential:** the area of flat roofs on hot streets that could be turned into green roofs.

Together they follow a simple cause-and-effect chain: hot weather (I5) meets a paved center with little shade, which makes streets hot (I1, I4), which affects the people living there (I2, I3); greening is the response the twin lets users test (scenarios, I6).

| Priority | What the twin will do | Measurements used | Why the user needs it |
| --- | --- | --- | --- |
| Must have | Show the city center in 3D, with streets and buildings colored by how hot they get | I1, I2 | See where the problem is |
| Must have | List the hottest streets and how many older residents live on them | I1, I2 | Decide which streets to tackle first |
| Must have | Show how far each home is from the nearest cool place | I3 | Find areas with no place to cool down |
| Must have | Share all results through an open online data service | All | Let GGD Twente and others use the results in their own tools |
| Should have | Compare today with two prepared greening plans (e.g. 20 new trees) | I2, I4 | Test ideas before spending money |
| Should have | Show the current temperature and warn when a heat wave starts | I5 | Act quickly during a heat wave |
| Nice to have | Show which flat roofs could become green roofs | I6 | Plan long-term measures |
| Only if time allows | Let users place their own trees, use real walking routes, add local sensors | I2–I5 | Richer what-if testing |

We shall see how complex time allows this project to become.

**How will you measure these outcomes?**

Define a few SMART indicators. Each indicator must be Specific, Measurable, Achievable, Realistic and Timely.

| Indicator name | Description | Unit of measurement | Frequency |
| --- | --- | --- | --- |
| I1 – Hot streets | Share of street length where the "feels-like" temperature (PET) is above 35 °C on a hot afternoon, from the Overijssel heat map combined with BGT street segments | % of street length | Once per scenario; updated when a new heat map is published |
| I2 – Older residents on hot streets | Estimated number of residents aged 65+ living in homes within 20 m of a hot street (BAG dwellings × CBS share of 65+ per neighborhood) | Number of people | Once per scenario; updated yearly with new CBS figures |
| I3 – Distance to a cool place | Straight-line distance from each home to the nearest park, square or water with PET below 35 °C | Meters (median, and % of homes more than 300 m away) | Once per scenario |
| I4 – Shaded sidewalks | Share of sidewalk area in shade at 3 p.m. on July 21, from a shadow analysis of buildings and trees | % of sidewalk area | Once per scenario (baseline and each greening plan) |
| I5 – Current temperature | Live air temperature at KNMI weather station Twenthe; the twin flags when it reaches 27 °C, the National Heat Plan temperature | °C | Every 10 minutes |
| I6 – Green-roof potential | Area of flat roofs (slope under 5°) on buildings along hot streets | m² | Once |

Add as many indicators as you need.

## 2. Collection and Interactions

### 2.1 Data needs

Explain which data you need, whether it is available, and whether it is open source or proprietary.

| Data needed | Purpose in the Digital Twin | Available? (yes / no / partly) | Open source or proprietary | Source and link | How you will collect or access it |
| --- | --- | --- | --- | --- | --- |
| 3D buildings (LoD2.2, 3D Tiles) | 3D base of the city in the viewer | Yes | Open (CC BY 4.0); linked, not copied | [PDOK 3D Tiles Gebouwen](https://app.pdok.nl/3d-viewer) | Streamed directly into the viewer |
| 3DBAG building models | Building heights and roof slopes for shadows and green roofs | Yes | Open (CC BY 4.0); can be shared with attribution | [3dbag.nl](https://3dbag.nl) | Download tiles for the area (CityJSON / GeoPackage) |
| BAG (addresses and buildings) | Which buildings have homes, and how many | Yes | Open (CC0) | [PDOK](https://www.pdok.nl) | Download through PDOK's online data service (OGC API) |
| BGT (large-scale topography) | Streets, sidewalks, parks, squares and water | Yes | Open (CC0) | [PDOK](https://www.pdok.nl) | Download through PDOK (OGC API / GeoPackage) |
| AHN (height model, 0.5 m) | Tree heights and terrain for the shadow analysis | Yes | Open (CC0) | [ahn.nl](https://www.ahn.nl) | Download GeoTIFF tiles for the area |
| Heat map (PET), Twents waternet | "Feels-like" temperature on a hot day | Yes | Open (public domain) | [Provincie Overijssel](https://services.geodataoverijssel.nl/geoserver/LIP/wms) | Download or read from the web map service; sample per street |
| Population by age per neighborhood | Share of residents aged 65+ | Yes | Open (CC BY 4.0, check on CBS site); can be shared with attribution | [CBS Kerncijfers wijken en buurten](https://www.cbs.nl) | Download table (CSV) |
| Live weather | Current temperature and heat-wave warning | Yes | Open (CC BY 4.0); needs a free API key, which is never shared | [KNMI Data Platform](https://dataplatform.knmi.nl) | Python script every 10 minutes |
| Citizen sensors (only if time allows) | Local temperatures inside the city center | Partly (few sensors measure temperature) | Open (RIVM Samen Meten) | [Samen Meten API](https://api-samenmeten.rivm.nl/v1.0) | Hourly query for sensors in the area |
| Municipal tree register | Existing trees | Partly (to be checked) | Open if published by Enschede | Gemeente Enschede open data | Download if available; otherwise trees derived from AHN + BGT |
| Aerial images 30 cm (course data) | Visual checks | On request | Restricted (ITC/UT); **not shared** in the repository | Course coordinator | Request from course; described in `final/data/README.md` only |

**Sharing:** only open data is committed to GitHub, with attribution where required. Restricted data is described but not uploaded, and API keys stay in a local file that is excluded from Git.

Add as many datasets as you need.

## 3. Process and Analysis

### 3.1 How can the data interact with each other?

Two objects connect all the data: the **street** and the **building**.

- **Streets** (from BGT) get a heat value from the heat map (I1) and a sidewalk area for the shade analysis (I4).
- **Buildings** link the BAG (number of homes) to 3DBAG (height and roof shape) through the shared BAG building ID, and to CBS (share of residents aged 65+) through the neighborhood code.
- Buildings within 20 m of a street are linked to it, so every street "knows" how many older residents live on it (I2), and every home knows its hottest street.
- **Cool places** are parks, squares and water from BGT where the heat map stays below 35 °C; each home is linked to the nearest one (I3).
- **Heights** from AHN and 3DBAG together form the surface used for shadows; trees from a greening plan are added to this surface to test their effect (I4).
- **Live temperature** from KNMI (I5) is linked by time, not location: it does not change the heat map, but switches the twin into heat-wave mode.

### 3.2 How can you process the data?

1. **Download and prepare:** Python scripts download all datasets for the city center, cut them to the study area and convert them to the Dutch coordinate system (EPSG:28992).
2. **Check:** every layer is opened in QGIS to check that it looks correct before it is used.
3. **Store:** all map data is loaded into a PostgreSQL/PostGIS database.
4. **Calculate the measurements:** SQL queries, written and tested in pgAdmin and saved as numbered `.sql` files, link streets, buildings and statistics and calculate I1, I2, I3 and I6. Raster steps (heat map per street) are done in QGIS or Python.
5. **Shadows:** the GRASS tool `r.sunmask` in QGIS calculates shade at 3 p.m. on July 21 on the AHN height model (I4). This is repeated for each greening plan, with the new trees added.
6. **Greening plans:** two plans (e.g. 20 new trees on Oude Markt; shade sails and green roofs) are prepared, and I2 and I4 are recalculated for each.
7. **3D assets:** simple tree and shade-sail models are made in Blender and exported as glTF so they can be shown in the viewer.
8. **Live data:** a Python script runs every 10 minutes, stores the KNMI temperature in the database and flags 27 °C (I5).
9. **Publish:** pygeoapi shares the result tables as an open online data service (OGC API – Features). The CesiumJS web viewer shows these results on top of the PDOK 3D buildings.

### 3.3 Flowchart

Show the relationships and processes that need to occur in your Digital Twin. Save an image in `figures/` or write the flowchart in [Mermaid](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams).

[Flowchart of the Digital Twin](figures/flowchart.png)

### 3.4 Methods and tools

| Step | Method | Tool | Why this choice? |
| --- | --- | --- | --- |
| _Processing or visualization step_ | _Your answer here._ | _Your answer here._ | _Your answer here._ |
| Download and prepare data | Scripts that download and cut data to the study area | Python (geopandas, rasterio) | One script rebuilds all data, so the work can be repeated |
| Check data and make report maps | Visual inspection; saved processing model | QGIS | Catches errors early; the saved model is a no-code backup; QGIS also tests my data service as an outside user |
| Store and combine data | Spatial database with SQL queries | PostgreSQL + PostGIS, pgAdmin | Easy to link streets, buildings and statistics; pgAdmin shows results on a map; queries saved as files. Alternative: GeoPackage files are simpler but cannot be updated live |
| Heat per street and exposed residents | Averaging the heat map per street; distance queries | QGIS / Python, PostGIS | Simple and reliable, because a validated heat map already exists, so no climate simulation is needed |
| Distance to a cool place | Straight-line distance to the nearest cool place | PostGIS | One query; real walking routes are added only if time allows |
| Shade | Shadow calculation for one sun position | GRASS `r.sunmask` in QGIS; CesiumJS shadows for visuals | Gives a number (I4) without writing my own code |
| 3D trees and shade sails | Simple 3D modeling, export to glTF | Blender | Free; glTF is the format the web viewer uses. Alternative: SketchUp is good for precise design but needs a paid version to export |
| Live temperature | Script that asks the API every 10 minutes | Python + scheduled task (cron) | KNMI data is open and reliable |
| Sharing results | Open online data service (OGC API – Features) | pygeoapi | Uses a current open standard so others can reuse the results. Alternative: GeoServer (older WFS standard, harder to set up) |
| 3D viewer for users | Web viewer showing 3D buildings and results | CesiumJS on GitHub Pages | Free, runs in any browser via a link, and streams PDOK 3D buildings directly. Alternatives: ArcGIS Online (paid license) or Unreal Engine (realistic and VR-ready, but a heavy desktop app that is hard to connect to live data) |

## 4. Insights

### 4.1 UI mockup

Create the mockup by hand, in Figma or with a similar tool, and save an image in `figures/`.

[UI mockup of the Digital Twin](figures/ui-mockup.png)


### 4.2 User interaction and expected outcomes

**How does the user interact with the Digital Twin?**

_Your answer here._

**What are the expected outcomes?**

_Your answer here._
