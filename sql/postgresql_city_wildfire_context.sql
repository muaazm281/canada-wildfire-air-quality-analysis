-- Link each city-day to large fires reported within the prior 7 days and 500 km.
-- This is a proximity/context measure, not proof that a fire caused local PM2.5.

DROP TABLE IF EXISTS fact_city_daily_wildfire_context CASCADE;
DROP TABLE IF EXISTS dim_date CASCADE;

CREATE TABLE dim_date AS
SELECT
    calendar_date::DATE AS calendar_date,
    EXTRACT(YEAR FROM calendar_date)::INTEGER AS year,
    EXTRACT(QUARTER FROM calendar_date)::INTEGER AS quarter,
    EXTRACT(MONTH FROM calendar_date)::INTEGER AS month_number,
    TO_CHAR(calendar_date, 'FMMonth') AS month_name,
    CASE
        WHEN EXTRACT(MONTH FROM calendar_date) IN (12, 1, 2) THEN 'Winter'
        WHEN EXTRACT(MONTH FROM calendar_date) IN (3, 4, 5) THEN 'Spring'
        WHEN EXTRACT(MONTH FROM calendar_date) IN (6, 7, 8) THEN 'Summer'
        ELSE 'Fall'
    END AS season
FROM GENERATE_SERIES(
    DATE '2022-01-01',
    DATE '2024-12-31',
    INTERVAL '1 day'
) AS dates(calendar_date);

ALTER TABLE dim_date ADD PRIMARY KEY (calendar_date);

CREATE TABLE fact_city_daily_wildfire_context AS
WITH candidate_fires AS (
    SELECT
        c.city,
        c.observation_date,
        f.nfdb_fire_id,
        f.size_ha,
        6371.0 * ACOS(
            LEAST(1.0, GREATEST(-1.0,
                COS(RADIANS(c.city_latitude))
                * COS(RADIANS(f.latitude))
                * COS(RADIANS(f.longitude) - RADIANS(c.city_longitude))
                + SIN(RADIANS(c.city_latitude))
                * SIN(RADIANS(f.latitude))
            ))
        ) AS distance_km
    FROM fact_city_daily_pm25 AS c
    JOIN fact_wildfire_2022_2024 AS f
      ON f.report_date BETWEEN c.observation_date - 7 AND c.observation_date
     AND f.latitude IS NOT NULL
     AND f.longitude IS NOT NULL
),
nearby_summary AS (
    SELECT
        city,
        observation_date,
        COUNT(*) FILTER (WHERE distance_km <= 500) AS nearby_fire_count,
        SUM(size_ha) FILTER (WHERE distance_km <= 500) AS nearby_fire_area_ha,
        MIN(distance_km) FILTER (WHERE distance_km <= 500) AS nearest_fire_km
    FROM candidate_fires
    GROUP BY city, observation_date
)
SELECT
    c.*,
    COALESCE(n.nearby_fire_count, 0)::INTEGER AS nearby_fire_count,
    COALESCE(n.nearby_fire_area_ha, 0) AS nearby_fire_area_ha,
    n.nearest_fire_km,
    CASE WHEN COALESCE(n.nearby_fire_count, 0) > 0 THEN 1 ELSE 0 END
        AS wildfire_context_flag
FROM fact_city_daily_pm25 AS c
LEFT JOIN nearby_summary AS n
  ON c.city = n.city
 AND c.observation_date = n.observation_date;

CREATE UNIQUE INDEX idx_city_wildfire_context_city_date
    ON fact_city_daily_wildfire_context (city, observation_date);

CREATE INDEX idx_city_wildfire_context_date
    ON fact_city_daily_wildfire_context (observation_date);

COMMENT ON TABLE fact_city_daily_wildfire_context IS
    'City PM2.5 with large-fire reports within 500 km during the same day or prior 7 days; context only, not causal attribution.';
