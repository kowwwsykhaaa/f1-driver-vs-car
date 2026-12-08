DROP VIEW IF EXISTS teammate_gap;
CREATE VIEW teammate_gap AS
WITH base AS (
  SELECT r.race_id, ra.season, ra.round, ra.circuit_id,
         r.constructor_id, r.driver_id, r.position AS race_pos,
         q.quali_pos,
         COUNT(*) OVER (PARTITION BY r.race_id, r.constructor_id) AS n_cars,
         (r.status IN ('Finished', 'Lapped') OR r.status LIKE '+%') AS classified
  FROM results r
  JOIN races ra ON ra.race_id = r.race_id
  LEFT JOIN qualifying q ON q.race_id = r.race_id AND q.driver_id = r.driver_id
),
pair AS (
  SELECT *,
         SUM(race_pos)  OVER (PARTITION BY race_id, constructor_id) - race_pos  AS mate_race_pos,
         SUM(quali_pos) OVER (PARTITION BY race_id, constructor_id) - quali_pos AS mate_quali_pos,
         SUM(classified) OVER (PARTITION BY race_id, constructor_id) AS n_classified
  FROM base
  WHERE n_cars = 2
)
SELECT season, round, circuit_id, constructor_id, driver_id,
       race_pos, quali_pos,
       mate_race_pos - race_pos   AS race_gap,
       mate_quali_pos - quali_pos AS quali_gap
FROM pair
WHERE n_classified = 2;