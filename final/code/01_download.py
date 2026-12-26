"""Download open data for the AOI plus a margin into data/raw/."""
import geopandas as gpd
import requests
from rasterio.io import MemoryFile
from rasterio.merge import merge
import rasterio
from config import AOI_CODE, MARGIN, RAW, SEARCH_BBOX

RD = "http://www.opengis.net/def/crs/EPSG/0/28992"
BAG = "https://api.pdok.nl/kadaster/bag/ogc/v2"
BGT = "https://api.pdok.nl/lv/bgt/ogc/v1"
CBS = "https://api.pdok.nl/cbs/wijken-en-buurten-2024/ogc/v1"
NWB = "https://service.pdok.nl/rws/nationaal-wegenbestand-wegen/wfs/v1_0"
AHN = "https://service.pdok.nl/rws/ahn/wcs/v1_0"


def ogc_items(base, collection, bbox, bbox_crs=None):
    """Read all pages of an OGC API - Features collection as RD New."""
    url = f"{base}/collections/{collection}/items"
    params = {"f": "json", "limit": 1000, "crs": RD,
              "bbox": ",".join(str(v) for v in bbox)}
    if bbox_crs:
        params["bbox-crs"] = bbox_crs
    features = []
    while url:
        r = requests.get(url, params=params, timeout=60)
        r.raise_for_status()
        page = r.json()
        for f in page["features"]:
            p = f["properties"]
            p["feature_id"] = str(f["id"])
            if p.get("pand.href"):   # link from a home to its building
                p["pand_id"] = p.pop("pand.href")[0].split("/")[-1]
            features.append(f)
        # the "next" link already contains all parameters
        url = next((l["href"] for l in page["links"] if l["rel"] == "next"), None)
        params = None
    print(f"{collection}: {len(features)} features")
    return gpd.GeoDataFrame.from_features(features, crs=28992)


def save(gdf, name):
    gdf.to_file(RAW / f"{name}.gpkg", layer=name, driver="GPKG")


def ahn(coverage, bbox, tile=500):
    """Download AHN in small tiles, because large WCS requests can be refused."""
    x0, y0, x1, y1 = (int(v) for v in bbox)
    files, parts = [], []
    for x in range(x0, x1, tile):
        for y in range(y0, y1, tile):
            r = requests.get(AHN, timeout=120, params={
                "service": "WCS", "version": "1.0.0", "request": "GetCoverage",
                "coverage": coverage, "crs": "EPSG:28992", "format": "image/tiff",
                "bbox": f"{x},{y},{x + tile},{y + tile}",
                "width": tile * 2, "height": tile * 2})
            if not r.headers.get("content-type", "").startswith("image/tiff"):
                raise SystemExit(f"AHN did not return a TIFF: {r.text[:300]}")
            files.append(MemoryFile(r.content))   # keep a reference to the data
            parts.append(files[-1].open())
    # the gap value of AHN confuses merge (all cells become 0), so set our own
    data, transform = merge(parts, nodata=-9999)
    known = data[(data > -100) & (data < 1000)]
    if known.size == 0 or known.max() == known.min():
        raise SystemExit(f"{coverage} is empty: do not continue")
    profile = parts[0].profile | {
        "driver": "GTiff", "height": data.shape[1], "width": data.shape[2],
        "transform": transform, "crs": "EPSG:28992", "compress": "deflate",
        "nodata": -9999}
    with rasterio.open(RAW / f"{coverage}.tif", "w", **profile) as dst:
        dst.write(data)
    print(f"{coverage}: {data.shape[2]} x {data.shape[1]} cells, "
          f"{known.min():.1f} to {known.max():.1f} m, "
          f"{100 - 100 * known.size / data.size:.0f}% gaps")


if __name__ == "__main__":
    RAW.mkdir(parents=True, exist_ok=True)
    buurten = ogc_items(CBS, "buurten", SEARCH_BBOX)
    save(buurten, "buurten")
    aoi = buurten[buurten.buurtcode == AOI_CODE]
    b = aoi.total_bounds
    box = (b[0] - MARGIN, b[1] - MARGIN, b[2] + MARGIN, b[3] + MARGIN)
    box = tuple(round(v) for v in box)
    print("Data box (RD New):", box)

    for name in ("pand", "verblijfsobject"):
        save(ogc_items(BAG, name, box, RD), name)
    for name in ("wegdeel", "begroeidterreindeel", "waterdeel"):
        gdf = ogc_items(BGT, name, box, RD)
        # BGT also returns objects that no longer exist: keep current ones only
        save(gdf[gdf.eind_registratie.isna()], name)

    roads, page = [], None
    while page is None or len(page) == 1000:   # the WFS returns 1000 per page
        r = requests.get(NWB, timeout=60, params={
            "service": "WFS", "version": "2.0.0", "request": "GetFeature",
            "typeNames": "nationaal-wegenbestand-wegen:wegvakken",
            "bbox": ",".join(map(str, box)), "outputFormat": "application/json",
            "count": 1000, "startIndex": len(roads)})
        r.raise_for_status()
        page = r.json()["features"]
        roads += page
    nwb = gpd.GeoDataFrame.from_features(roads, crs=28992)
    print(f"nwb: {len(nwb)} features")
    save(nwb, "nwb")

    ahn("dsm_05m", box)
    ahn("dtm_05m", box)