"""Shade (I4) and heat per street (I1) for today and both greening plans."""
import geopandas as gpd
import numpy as np
import pandas as pd
import pvlib
import rasterio
from rasterio.features import rasterize, shapes
from rasterio.warp import Resampling, reproject
from scipy.ndimage import distance_transform_edt
from shapely.geometry import shape
from sqlalchemy import create_engine
from config import (CANOPY_MIN, DB_URL, MIN_COOL_AREA, PET_COOL, PET_SHADE_DROP,
                    PROCESSED, RAW, SCENARIO_NAMES, SCENARIOS, SUN_TIME)

engine = create_engine(DB_URL)


def read_ahn(name):
    with rasterio.open(RAW / f"{name}.tif") as src:
        a = src.read(1).astype("float32")
        a[(a == src.nodata) | (np.abs(a) > 1000)] = np.nan   # gaps in AHN
        return a, src.transform


def fill(a):
    """Fill gaps with the nearest known value."""
    idx = distance_transform_edt(np.isnan(a), return_distances=False,
                                 return_indices=True)
    return a[tuple(idx)]


def burn(geoms, value=1, dtype="uint8"):
    """Turn polygons into a raster on the AHN grid."""
    pairs = [(g, value) for g in geoms if g is not None and not g.is_empty]
    if not pairs:
        return np.zeros(shape_, dtype)
    return rasterize(pairs, out_shape=shape_, transform=transform, dtype=dtype)


def cast_shadow(surface, ground, azimuth, altitude, cell):
    """True where something in the direction of the sun blocks it."""
    rows, cols = surface.shape
    shaded = np.zeros(surface.shape, bool)
    slope = np.tan(np.radians(altitude))
    reach = float(np.max(surface) - np.min(ground)) / slope
    for d in np.arange(cell, reach + cell, cell):
        # cell to look at: d meters toward the sun (rows count southward)
        dr = int(round(-d * np.cos(np.radians(azimuth)) / cell))
        dc = int(round(d * np.sin(np.radians(azimuth)) / cell))
        if abs(dr) >= rows or abs(dc) >= cols:
            break
        here = (slice(max(0, -dr), rows - max(0, dr)),
                slice(max(0, -dc), cols - max(0, dc)))
        there = (slice(max(0, dr), rows - max(0, -dr)),
                 slice(max(0, dc), cols - max(0, -dc)))
        shaded[here] |= surface[there] > ground[here] + d * slope
    return shaded


def write(name, a):
    with rasterio.open(PROCESSED / name, "w", driver="GTiff", count=1,
                       height=a.shape[0], width=a.shape[1], dtype=a.dtype,
                       crs="EPSG:28992", transform=transform,
                       compress="deflate") as dst:
        dst.write(a, 1)


# --- 1. Surfaces -----------------------------------------------------------
dsm, transform = read_ahn("dsm_05m")
dtm, _ = read_ahn("dtm_05m")
shape_, cell = dsm.shape, transform.a
ground = fill(dtm)
surface = np.where(np.isnan(dsm), ground, dsm)
pand = gpd.read_postgis("SELECT geom FROM raw.pand", engine)
is_building = burn(pand.geom) == 1

# --- 2. Heat map on the same grid ------------------------------------------
pet = np.full(shape_, np.nan, "float32")
with rasterio.open(RAW / "pet.tif") as src:
    print("PET map: cell size", src.res, "crs", src.crs, "nodata", src.nodata)
    reproject(rasterio.band(src, 1), pet, dst_transform=transform,
              dst_crs="EPSG:28992", dst_nodata=np.nan, resampling=Resampling.average
              if src.res[0] < cell else Resampling.nearest)
print(f"PET range: {np.nanmin(pet):.1f} to {np.nanmax(pet):.1f} °C")
if not 15 < np.nanmedian(pet) < 60:
    raise SystemExit("These are not PET values in °C. Check the heat map file.")

# --- 3. Sun ----------------------------------------------------------------
when = pd.Timestamp(SUN_TIME, tz="Europe/Amsterdam")
sun = pvlib.solarposition.get_solarposition([when], 52.22, 6.89).iloc[0]
print(f"Sun at {when}: azimuth {sun.azimuth:.1f}°, altitude {sun.elevation:.1f}°")

# --- 4. Zones --------------------------------------------------------------
areas = gpd.read_postgis("SELECT * FROM twin.segment_areas", engine)
aoi = burn(gpd.read_postgis("SELECT geom FROM twin.aoi", engine).geom) == 1
walk = burn(gpd.read_postgis(
    "SELECT geom FROM raw.wegdeel WHERE functie IN "
    "('voetpad', 'voetgangersgebied')", engine).geom) == 1
public = burn(gpd.read_postgis(
    "SELECT geom FROM raw.begroeidterreindeel UNION ALL "
    "SELECT geom FROM raw.waterdeel UNION ALL SELECT geom FROM raw.wegdeel "
    "WHERE functie IN ('voetpad', 'voetgangersgebied')", engine).geom) == 1


def zone_mean(values, geom):
    """Mean of a raster inside one polygon."""
    x0, y0, x1, y1 = geom.bounds
    c0, r0 = (int(v) for v in ~transform * (x0, y1))
    c1, r1 = (int(v) + 1 for v in ~transform * (x1, y0))
    r0, c0 = max(r0, 0), max(c0, 0)
    window = values[r0:r1, c0:c1]
    t = transform * transform.translation(c0, r0)
    mask = rasterize([(geom, 1)], out_shape=window.shape, transform=t) == 1
    inside = window[mask]
    inside = inside[~np.isnan(inside)]
    return float(inside.mean()) if inside.size else None


# --- 5. One run per scenario -----------------------------------------------
segment_rows, city_rows, cool = [], [], []
base_shade = None
for name in SCENARIO_NAMES:
    s, extra = surface.copy(), np.zeros(shape_, bool)
    if name != "today":
        plan = gpd.read_file(SCENARIOS / f"{name}.geojson").to_crs(28992)
        for f in plan.itertuples():
            # trees are points with crown_radius; shade sails are polygons
            g = (f.geometry.buffer(f.crown_radius)
                 if f.geometry.geom_type == "Point" else f.geometry)
            m = (burn([g]) == 1) & ~is_building
            s[m] = np.maximum(s[m], ground[m] + f.height)
            extra |= m
    canopy = ((s - ground > CANOPY_MIN) & ~is_building) | extra
    shade = cast_shadow(s, ground, sun.azimuth, sun.elevation, cell) | canopy
    if name == "today":
        base_shade = shade
    new_shade = shade & ~base_shade
    pet_s = np.where(new_shade, pet - PET_SHADE_DROP, pet)
    write(f"shade_{name}.tif", shade.astype("uint8"))

    # A pavement under a building (arcade) is not measured as sidewalk
    city_rows.append({"scenario": name, "sidewalk_shade_pct": round(
        100 * float(shade[aoi & walk & ~is_building].mean()), 1)})
    for a in areas.itertuples():
        if a.geom is None or a.geom.is_empty:
            continue
        value = (zone_mean(pet_s, a.geom) if a.kind == "street" else
                 zone_mean(np.where(shade, 100.0, 0.0), a.geom))
        segment_rows.append((name, a.segment_id,
                             "pet" if a.kind == "street" else "shade_pct", value))

    is_cool = (pet_s < PET_COOL) & public & ~is_building
    for g, _ in shapes(is_cool.astype("uint8"), mask=is_cool, transform=transform):
        g = shape(g)
        if g.area >= MIN_COOL_AREA:
            cool.append({"scenario": name, "area_m2": round(g.area),
                         "geom": g.simplify(0.5)})
    print(name, city_rows[-1])

# --- 6. Back to PostGIS ----------------------------------------------------
t = pd.DataFrame(segment_rows, columns=["scenario", "segment_id", "k", "v"])
t = t.pivot(index=["scenario", "segment_id"], columns="k", values="v").reset_index()
t.to_sql("segment_values", engine, schema="twin", if_exists="replace", index=False)
pd.DataFrame(city_rows).to_sql("city_shade", engine, schema="twin",
                               if_exists="replace", index=False)
gpd.GeoDataFrame(cool, geometry="geom", crs=28992).to_postgis(
    "cool_places", engine, schema="twin", if_exists="replace", index=False)