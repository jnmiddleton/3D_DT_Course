"""Cut the national downloads (heat map and 3DBAG) to the study area.

  python 01b_clip_pet.py                 uses 3dbag_nl.gpkg.zip in Downloads
  python 01b_clip_pet.py "other path"    uses another .zip or .gpkg file
"""
import shutil
import sqlite3
import sys
import zipfile
from pathlib import Path
import geopandas as gpd
import numpy as np
import rasterio
import shapely
from rasterio.merge import merge
from config import RAW

# Your own Downloads folder, for example C:/Users/jesmi/Downloads
BAG3D = Path.home() / "Downloads" / "3dbag_nl.gpkg.zip"
NODATA = 55537   # from PET_ahn4.vrt: buildings and water have no value


def clip_pet(box):
    """Join the PET tiles and save the study area as data/raw/pet.tif."""
    tiles = sorted((RAW / "pet_tiles").glob("*.tif"))
    if not tiles:
        print("PET skipped: put tile_44_clipped.tif and tile_50_clipped.tif "
              "in data/raw/pet_tiles")
        return
    print("PET tiles:", [t.name for t in tiles])
    data, transform = merge(tiles, bounds=box, res=2, nodata=NODATA)
    values = data[data != NODATA]
    if values.size == 0:
        raise SystemExit("No values: these tiles do not cover the study area")
    with rasterio.open(RAW / "pet.tif", "w", driver="GTiff", count=1,
                       height=data.shape[1], width=data.shape[2], dtype="uint16",
                       crs="EPSG:28992", transform=transform, nodata=NODATA,
                       compress="deflate") as dst:
        dst.write(data)
    print(f"pet.tif: {data.shape[2]} x {data.shape[1]} cells of 2 m")
    print(f"PET: {values.min()} to {values.max()} °C, median {np.median(values):.0f}")
    half = data.shape[2] // 2
    for name, part in (("west", data[0, :, :half]), ("east", data[0, :, half:])):
        print(f"  {name} half without a value (buildings, water): "
              f"{100 * (part == NODATA).mean():.0f}%")
    for limit in (35, 38, 41, 44):
        print(f"Hotter than {limit} °C: {100 * (values > limit).mean():.0f}% of the cells")


def unzip(path):
    """Unpack the .gpkg next to the .zip (only once) and return its path."""
    with zipfile.ZipFile(path) as z:
        item = next((i for i in z.infolist() if i.filename.endswith(".gpkg")), None)
        if item is None:
            raise SystemExit(f"No .gpkg in {path.name}: {z.namelist()[:5]}")
        target = path.with_name(Path(item.filename).name)
        if target.exists() and target.stat().st_size == item.file_size:
            print("Already unpacked:", target)
            return target
        need, free = item.file_size / 1e9, shutil.disk_usage(path.parent).free / 1e9
        print(f"Unpacking {target.name}: {need:.1f} GB ({free:.1f} GB free)")
        if need > free - 5:
            raise SystemExit("Not enough disk space: free some up, or download "
                             "only the tiles of Enschede from 3dbag.nl")
        part = target.with_name(target.name + ".part")   # until it is complete
        with z.open(item) as src, open(part, "wb") as dst:
            done, step = 0, max(item.file_size // 10, 1)
            while block := src.read(16 * 1024 * 1024):
                dst.write(block)
                if (done + len(block)) // step > done // step:
                    print(f"  {100 * (done + len(block)) / item.file_size:.0f}%",
                          flush=True)
                done += len(block)
        part.replace(target)
    return target


def wkb(blob):
    """Remove the GeoPackage header, so that shapely can read the geometry."""
    if blob is None:
        return None
    envelope = {0: 0, 1: 32, 2: 48, 3: 48, 4: 64}[(blob[3] >> 1) & 7]
    return bytes(blob[8 + envelope:])


def clip_3dbag(path, box):
    """Save the 3DBAG buildings of the study area under fixed column names."""
    if path.suffix == ".zip":
        path = unzip(path)
    if path.suffix != ".gpkg":
        raise SystemExit("This needs a .gpkg file, or a .zip with one inside")
    # Read with sqlite3: a GeoPackage is a SQLite database, and pyogrio cannot
    # open 3DBAG files that contain a layer of mixed 3D geometry
    con = sqlite3.connect(path.resolve().as_uri() + "?mode=ro", uri=True)
    layers = dict(con.execute(
        "SELECT table_name, column_name FROM gpkg_geometry_columns"))
    # the building layer has a new name in recent 3DBAG versions
    layer = next((n for n in ("pand", "building_multisurface_lod0")
                  if n in layers), None)
    if layer is None:
        raise SystemExit(f"No building layer found. Layers: {list(layers)}")
    geom = layers[layer]
    fields = [c[1] for c in con.execute(f'PRAGMA table_info("{layer}")')]
    names = {   # name used in this project: possible names in 3DBAG
        "identificatie": ["identificatie"],
        "b3_opp_dak_plat": ["b3_opp_dak_plat"],
        "b3_h_maaiveld": ["b3_z_maaiveld", "b3_h_maaiveld"],
        "b3_h_70p": ["b3_z_dak_70p", "b3_h_dak_70p", "b3_h_70p"],
    }
    # recent versions put "attribute__" in front of every name
    found = {new: next((p + o for o in old for p in ("", "attribute__")
                        if p + o in fields), None)
             for new, old in names.items()}
    print(f"3DBAG layer {layer}, columns: {found}")
    if not found["identificatie"] or not found["b3_opp_dak_plat"]:
        raise SystemExit(f"Columns are missing. Available: {fields}")

    columns = [o for o in found.values() if o]
    selected = ", ".join(f't."{c}"' for c in columns + [geom])
    index = f"rtree_{layer}_{geom}"
    if con.execute("SELECT 1 FROM sqlite_master WHERE name = ?",
                   (index,)).fetchone():
        # the spatial index finds the study area without reading the country
        rows = con.execute(
            f'SELECT {selected} FROM "{index}" r '
            f'JOIN "{layer}" t ON t.rowid = r.id '
            f'WHERE r.maxx >= ? AND r.minx <= ? AND r.maxy >= ? AND r.miny <= ?',
            (box.left, box.right, box.bottom, box.top)).fetchall()
    else:
        print("No spatial index: searching the whole file for building IDs of "
              "Enschede (0153). This can take several minutes.", flush=True)
        rows = con.execute(
            f'SELECT {selected} FROM "{layer}" t '
            f'WHERE substr(t."{found["identificatie"]}", -16, 4) = ?',
            ("0153",)).fetchall()
    con.close()
    gdf = gpd.GeoDataFrame(
        [r[:-1] for r in rows], columns=columns, crs=28992,
        geometry=shapely.from_wkb([wkb(r[-1]) for r in rows], on_invalid="ignore"))
    unread = gdf.geometry.isna()
    if unread.any():   # only the ID is used later, so an outline is not needed
        print(f"{unread.sum()} buildings without a readable outline (no problem)")
    gdf = gdf[unread | gdf.intersects(shapely.box(*box))]
    if gdf.empty:
        raise SystemExit("No buildings in the study area in this file")
    gdf = gdf.rename(columns={o: new for new, o in found.items() if o})
    for new in names:
        if new not in gdf:
            gdf[new] = np.nan
    gdf["identificatie"] = ("NL.IMBAG.Pand."
                            + gdf["identificatie"].astype(str).str[-16:])
    gdf = gdf.drop_duplicates("identificatie")
    gdf["geometry"] = gdf.geometry.force_2d()

    folder = RAW / "3dbag"
    folder.mkdir(exist_ok=True)
    gdf[list(names) + ["geometry"]].to_file(
        folder / "3dbag_clip.gpkg", layer="pand", driver="GPKG")
    height = gdf["b3_h_70p"] - gdf["b3_h_maaiveld"]
    print(f"3dbag_clip.gpkg: {len(gdf)} buildings, median height "
          f"{height.median():.1f} m, {height.isna().sum()} without a height")
    print("Example ID:", gdf["identificatie"].iloc[0])


if __name__ == "__main__":
    with rasterio.open(RAW / "dsm_05m.tif") as dsm:
        area = dsm.bounds
    clip_pet(area)
    bag3d = Path(sys.argv[1]) if len(sys.argv) > 1 else BAG3D
    if bag3d.exists():
        clip_3dbag(bag3d, area)
    else:
        print("3DBAG skipped, file not found:", bag3d)