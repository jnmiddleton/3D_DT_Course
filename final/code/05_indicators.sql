-- I1, I2, I3 and I6 for every scenario.
-- A street is hot from an average PET of 46 °C (PET_HOT in config.py).
DROP TABLE IF EXISTS twin.building_values, twin.kpi, twin.top_streets;

-- One row per building and scenario
CREATE TABLE twin.building_values AS
SELECT sc.scenario, b.building_id, b.homes, b.residents_65,
       hot.pet AS hottest_pet,
       coalesce(hot.pet >= 46, false) AS on_hot_street,
       cool.dist_cool_m
FROM (SELECT DISTINCT scenario FROM twin.segment_values) sc
CROSS JOIN twin.buildings b
LEFT JOIN LATERAL (
  SELECT max(v.pet) AS pet
  FROM twin.segments s
  JOIN twin.segment_values v USING (segment_id)
  WHERE v.scenario = sc.scenario AND ST_DWithin(s.geom, b.geom, 20)
) hot ON true
LEFT JOIN LATERAL (
  SELECT ST_Distance(c.geom, ST_PointOnSurface(b.geom)) AS dist_cool_m
  FROM twin.cool_places c WHERE c.scenario = sc.scenario
  ORDER BY 1 LIMIT 1
) cool ON true;

-- One row per scenario: the numbers for the result cards
CREATE TABLE twin.kpi AS
WITH i1 AS (
  SELECT v.scenario,
         100 * sum(ST_Length(s.geom)) FILTER (WHERE v.pet >= 46)
             / sum(ST_Length(s.geom)) AS hot_street_pct
  FROM twin.segments s JOIN twin.segment_values v USING (segment_id)
  WHERE v.pet IS NOT NULL
  GROUP BY v.scenario
), homes AS (
  SELECT scenario,
         sum(residents_65) FILTER (WHERE on_hot_street) AS residents_65_hot,
         100.0 * sum(homes) FILTER (WHERE dist_cool_m > 300) / sum(homes)
           AS homes_far_pct,
         percentile_cont(0.5) WITHIN GROUP (ORDER BY dist_cool_m)
           FILTER (WHERE homes > 0) AS median_dist_cool_m
  FROM twin.building_values GROUP BY scenario
), roofs AS (
  SELECT v.scenario, sum(b.flat_roof_m2) AS green_roof_m2
  FROM twin.building_values v JOIN twin.buildings b USING (building_id)
  WHERE v.on_hot_street GROUP BY v.scenario
)
SELECT scenario,
       round(coalesce(hot_street_pct, 0)::numeric, 1) AS i1_hot_street_pct,
       round(coalesce(residents_65_hot, 0)::numeric) AS i2_residents_65_hot,
       round(coalesce(homes_far_pct, 0)::numeric, 1) AS i3_homes_far_pct,
       round(median_dist_cool_m::numeric) AS i3_median_dist_m,
       c.sidewalk_shade_pct AS i4_sidewalk_shade_pct,
       round(coalesce(green_roof_m2, 0)::numeric) AS i6_flat_roof_m2
FROM i1 JOIN homes USING (scenario) JOIN twin.city_shade c USING (scenario)
LEFT JOIN roofs USING (scenario);

-- Top 10: hot streets with the most residents aged 65+ (each building once)
CREATE TABLE twin.top_streets AS
SELECT street, count(*) AS buildings, round(sum(residents_65)::numeric, 1) AS residents_65,
       round(max(pet)::numeric, 1) AS max_pet
FROM (
  SELECT s.street, b.building_id, b.residents_65, max(v.pet) AS pet
  FROM twin.segments s
  JOIN twin.segment_values v ON v.segment_id = s.segment_id
       AND v.scenario = 'today' AND v.pet >= 46
  JOIN twin.buildings b ON ST_DWithin(s.geom, b.geom, 20)
  GROUP BY s.street, b.building_id, b.residents_65
) x
GROUP BY street ORDER BY sum(residents_65) DESC NULLS LAST LIMIT 10;

SELECT * FROM twin.kpi ORDER BY scenario = 'today' DESC, scenario;