-- Turns raw layers into the two key objects: street segments and buildings.
DROP SCHEMA IF EXISTS twin CASCADE;
CREATE SCHEMA twin;

-- Study area
CREATE TABLE twin.aoi AS
SELECT buurtcode, buurtnaam, aantal_inwoners AS residents,
       percentage_personen_65_jaar_en_ouder AS pct_65, geom
FROM raw.buurten WHERE buurtcode = 'BU01530000';

-- Street centerlines from NWB, clipped to the AOI and cut into pieces of <= 50 m
CREATE TABLE twin.segments AS
WITH clipped AS (
  SELECT n.wvkid, n.sttnaam AS street,
         (ST_Dump(ST_LineMerge(ST_CollectionExtract(
            ST_Intersection(n.geom, a.geom), 2)))).geom AS geom
  FROM raw.nwb n JOIN twin.aoi a ON ST_Intersects(n.geom, a.geom)
), counted AS (
  SELECT *, ceil(ST_Length(geom) / 50.0)::int AS n
  FROM clipped WHERE ST_Length(geom) > 5
)
SELECT row_number() OVER (ORDER BY street, wvkid, i)::int AS segment_id,
       street,
       ST_LineSubstring(geom, (i - 1)::float / n, i::float / n)
         ::geometry(LineString, 28992) AS geom
FROM counted, generate_series(1, n) AS i;
ALTER TABLE twin.segments ADD PRIMARY KEY (segment_id);
CREATE INDEX ON twin.segments USING gist (geom);

-- Street surface and sidewalk surface within 10 m of each segment
CREATE TABLE twin.segment_areas AS
SELECT s.segment_id, k.kind,
       ST_Multi(ST_CollectionExtract(ST_Union(
         ST_Intersection(w.geom, ST_Buffer(s.geom, 10, 'endcap=flat'))), 3))
         ::geometry(MultiPolygon, 28992) AS geom
FROM twin.segments s
JOIN raw.wegdeel w ON ST_DWithin(s.geom, w.geom, 10)
CROSS JOIN (VALUES ('street'), ('sidewalk')) AS k(kind)
WHERE k.kind = 'street'
   OR w.functie IN ('voetpad', 'voetgangersgebied')
GROUP BY s.segment_id, k.kind;

-- Buildings in the AOI with their number of homes and roof data.
-- Residents of the buurt are spread evenly over its homes.
CREATE TABLE twin.buildings AS
WITH homes AS (
  SELECT pand_id, count(*) AS homes
  FROM raw.verblijfsobject
  WHERE gebruiksdoel LIKE '%woonfunctie%'
    AND status LIKE 'Verblijfsobject in gebruik%'
  GROUP BY pand_id
), inside AS (
  SELECT p.identificatie AS building_id, coalesce(h.homes, 0)::int AS homes,
         b.b3_opp_dak_plat AS flat_roof_m2,
         b.b3_h_70p - b.b3_h_maaiveld AS height_m,
         a.residents * a.pct_65 / 100.0 AS total_65, p.geom
  FROM raw.pand p
  JOIN twin.aoi a ON ST_Within(ST_PointOnSurface(p.geom), a.geom)
  LEFT JOIN homes h ON h.pand_id = p.feature_id
  LEFT JOIN raw.bag3d b ON b.identificatie = 'NL.IMBAG.Pand.' || p.identificatie
)
SELECT building_id, homes, flat_roof_m2, height_m,
       total_65 * homes / nullif(sum(homes) OVER (), 0) AS residents_65,
       geom::geometry(Geometry, 28992) AS geom
FROM inside;
ALTER TABLE twin.buildings ADD PRIMARY KEY (building_id);
CREATE INDEX ON twin.buildings USING gist (geom);

-- Checks: read these numbers before you continue
SELECT label AS "City neighborhood, Enschede",
       to_char(value, CASE unit WHEN ' km' THEN 'FM990.0' ELSE 'FM999,990' END) || unit AS "Result",
       source AS "Based on"
FROM (
  SELECT 1 AS nr, 'Street segments (max. 50 m)' AS label,
         count(*)::numeric AS value, '' AS unit, 'NWB' AS source FROM twin.segments
  UNION ALL SELECT 2, 'Total street length',
         sum(ST_Length(geom))::numeric / 1000, ' km', 'NWB' FROM twin.segments
  UNION ALL SELECT 3, 'Buildings', count(*), '', 'BAG' FROM twin.buildings
  UNION ALL SELECT 4, 'Homes', sum(homes), '', 'BAG' FROM twin.buildings
  UNION ALL SELECT 5, 'Residents aged 65+ (estimate)',
         sum(residents_65)::numeric, '', 'CBS 2024, BAG' FROM twin.buildings
  UNION ALL SELECT 6, 'Buildings without 3DBAG data',
         count(*) FILTER (WHERE height_m IS NULL), '', 'BAG, 3DBAG' FROM twin.buildings
) AS checks
ORDER BY nr;