"""Load the raw vector layers into PostGIS, schema raw."""
import geopandas as gpd
import pandas as pd
from sqlalchemy import create_engine, text
from config import DB_URL, RAW

LAYERS = {   # table: columns to keep
    "buurten": ["buurtcode", "buurtnaam", "aantal_inwoners",
                "percentage_personen_65_jaar_en_ouder"],
    "pand": ["feature_id", "identificatie"],
    "verblijfsobject": ["identificatie", "pand_id", "gebruiksdoel", "status",
                        "openbare_ruimte_naam"],
    "wegdeel": ["functie"],
    "begroeidterreindeel": ["fysiek_voorkomen"],
    "waterdeel": [],
    "nwb": ["wvkId", "sttNaam"],
}

# BAG also lists buildings that are not there (yet, or any more)
NOT_STANDING = ["Pand gesloopt", "Niet gerealiseerd pand",
                "Pand ten onrechte opgevoerd", "Bouwvergunning verleend",
                "Bouw gestart"]

engine = create_engine(DB_URL)


def load(gdf, table):
    gdf = gdf.rename_geometry("geom")
    gdf.columns = [c.lower() for c in gdf.columns]
    gdf.to_postgis(table, engine, schema="raw", index=False)   # adds an index
    print(f"raw.{table}: {len(gdf)} rows")


if __name__ == "__main__":
    with engine.begin() as con:
        con.execute(text("CREATE EXTENSION IF NOT EXISTS postgis"))
        con.execute(text("DROP SCHEMA IF EXISTS raw CASCADE"))
        con.execute(text("CREATE SCHEMA raw"))

    for table, columns in LAYERS.items():
        gdf = gpd.read_file(RAW / f"{table}.gpkg")
        if table == "pand":
            gdf = gdf[~gdf.status.isin(NOT_STANDING)]
        load(gdf[columns + ["geometry"]], table)

    # 3DBAG tiles are downloaded by hand; every .gpkg in raw/3dbag is loaded
    tiles = []
    for path in sorted((RAW / "3dbag").glob("*.gpkg")):
        tiles.append(gpd.read_file(path, layer="pand").to_crs(28992))
    if not tiles:
        raise SystemExit("Put the 3DBAG tiles in data/raw/3dbag first")
    bag3d = pd.concat(tiles).drop_duplicates("identificatie")
    bag3d["geometry"] = bag3d.geometry.force_2d()
    load(bag3d[["identificatie", "b3_opp_dak_plat", "b3_h_maaiveld",
                "b3_h_70p", "geometry"]], "bag3d")