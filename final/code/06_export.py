"""Export results for the API (GeoPackage) and the viewer (GeoJSON + JSON)."""
import json
import geopandas as gpd
import pandas as pd
from sqlalchemy import create_engine
from config import DB_URL, PROCESSED, SCENARIO_NAMES, SCENARIOS

engine = create_engine(DB_URL)
gpkg = PROCESSED / "results.gpkg"
gpkg.unlink(missing_ok=True)


def columns(fields):
    """One column per field and scenario, e.g. pet_today, pet_plan_a."""
    return ", ".join(
        f"max(v.{f}) FILTER (WHERE v.scenario = '{s}') AS {f}_{s}"
        for f in fields for s in SCENARIO_NAMES)


def export(sql, name, id_field=None):
    gdf = gpd.read_postgis(sql, engine).to_crs(4326)
    numbers = gdf.select_dtypes("number").columns
    gdf[numbers] = gdf[numbers].round(1)
    if id_field is None:
        id_field = "id"
        gdf.insert(0, "id", range(1, len(gdf) + 1))
    gdf.to_file(gpkg, layer=name, driver="GPKG")
    gdf.to_file(PROCESSED / f"{name}.geojson", driver="GeoJSON",
                coordinate_precision=6)
    print(f"{name}: {len(gdf)} features")


export(f"""SELECT s.segment_id, s.street, ST_Length(s.geom) AS length_m,
       (SELECT coalesce(sum(b.residents_65), 0) FROM twin.buildings b
        WHERE ST_DWithin(b.geom, s.geom, 20)) AS residents_65,
       CASE WHEN max(v.pet) FILTER (WHERE v.scenario = 'today') >= 46
            THEN 'yes' ELSE 'no' END AS hot_today,
       {columns(['pet', 'shade_pct'])}, s.geom
  FROM twin.segments s LEFT JOIN twin.segment_values v USING (segment_id)
  GROUP BY s.segment_id, s.street, s.geom""", "street_segments", "segment_id")

export(f"""SELECT b.building_id, b.homes, b.residents_65, b.height_m,
       b.flat_roof_m2,
       {columns(['hottest_pet', 'dist_cool_m'])}, b.geom
  FROM twin.buildings b JOIN twin.building_values v USING (building_id)
  GROUP BY b.building_id""", "buildings", "building_id")

export("SELECT scenario, area_m2, geom FROM twin.cool_places", "cool_places")

summary = {
    "kpi": pd.read_sql("SELECT * FROM twin.kpi", engine)
             .set_index("scenario").to_dict("index"),
    "top_streets": pd.read_sql("SELECT * FROM twin.top_streets "
                               "ORDER BY residents_65 DESC", engine)
                     .to_dict("records"),
}
(PROCESSED / "summary.json").write_text(json.dumps(summary, indent=2),
                                        encoding="utf-8")
for name in SCENARIO_NAMES[1:]:   # tree and sail positions for the 3D models
    plan = gpd.read_file(SCENARIOS / f"{name}.geojson").to_crs(28992)
    plan["area_m2"] = plan.area.round(1)
    plan["geometry"] = plan.representative_point()
    plan.to_crs(4326).to_file(PROCESSED / f"{name}_models.geojson",
                              driver="GeoJSON")
print(json.dumps(summary["kpi"], indent=2))