-- Create analysis and QA tables after loading the three raw tables.

DROP TABLE IF EXISTS qa_wildfire_annual CASCADE;
DROP TABLE IF EXISTS qa_air_quality_city_year CASCADE;
DROP TABLE IF EXISTS fact_wildfire_2022_2024 CASCADE;
DROP TABLE IF EXISTS fact_city_daily_pm25 CASCADE;
DROP TABLE IF EXISTS fact_air_quality_station_daily CASCADE;
DROP TABLE IF EXISTS dim_station CASCADE;

CREATE TABLE dim_station AS
WITH ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY naps_id
            ORDER BY source_year DESC
        ) AS row_num
    FROM raw_stations
)
SELECT
    naps_id,
    station_name,
    city,
    province,
    timezone_utc,
    latitude,
    longitude,
    site_type,
    land_use,
    scale
FROM ranked
WHERE row_num = 1;

CREATE UNIQUE INDEX idx_dim_station_id ON dim_station (naps_id);

CREATE TABLE fact_air_quality_station_daily AS
SELECT
    naps_id,
    observation_date,
    COUNT(concentration) AS valid_hour_count,
    AVG(concentration) AS pm25_daily_avg,
    MAX(concentration) AS pm25_daily_max
FROM raw_naps_hourly
WHERE concentration IS NOT NULL
GROUP BY naps_id, observation_date
HAVING COUNT(concentration) >= 18;

CREATE INDEX idx_station_daily_id_date
    ON fact_air_quality_station_daily (naps_id, observation_date);

CREATE TABLE fact_city_daily_pm25 AS
WITH station_days AS (
    SELECT
        d.observation_date,
        CASE
            WHEN s.city = 'METRO VANCOUVER - VANCOUVER (BC)' THEN 'VANCOUVER'
            WHEN POSITION(' (' IN s.city) > 0
                THEN LEFT(s.city, POSITION(' (' IN s.city) - 1)
            ELSE s.city
        END AS city,
        s.province,
        s.latitude,
        s.longitude,
        d.valid_hour_count,
        d.pm25_daily_avg,
        d.pm25_daily_max
    FROM fact_air_quality_station_daily AS d
    JOIN dim_station AS s
      ON d.naps_id = s.naps_id
)
SELECT
    observation_date,
    city,
    province,
    COUNT(*) AS station_count,
    AVG(pm25_daily_avg) AS pm25_city_daily_avg,
    MAX(pm25_daily_max) AS pm25_city_daily_max,
    AVG(valid_hour_count) AS avg_valid_hours,
    AVG(latitude) AS city_latitude,
    AVG(longitude) AS city_longitude,
    EXTRACT(YEAR FROM observation_date)::INTEGER AS year,
    EXTRACT(MONTH FROM observation_date)::INTEGER AS month_number,
    TO_CHAR(observation_date, 'FMMonth') AS month_name,
    CASE
        WHEN EXTRACT(MONTH FROM observation_date) IN (12, 1, 2) THEN 'Winter'
        WHEN EXTRACT(MONTH FROM observation_date) IN (3, 4, 5) THEN 'Spring'
        WHEN EXTRACT(MONTH FROM observation_date) IN (6, 7, 8) THEN 'Summer'
        ELSE 'Fall'
    END AS season
FROM station_days
GROUP BY observation_date, city, province;

CREATE UNIQUE INDEX idx_city_daily_city_date
    ON fact_city_daily_pm25 (city, observation_date);

CREATE TABLE fact_wildfire_2022_2024 AS
SELECT
    nfdb_fire_id,
    source_agency,
    source_fire_id,
    fire_name,
    latitude,
    CASE
        -- NL-2023-2023-603 is published with an impossible positive Canadian
        -- longitude. Preserve raw data and correct only the analysis layer.
        WHEN nfdb_fire_id = 'NL-2023-2023-603' AND longitude > 0
            THEN -longitude
        ELSE longitude
    END AS longitude,
    fire_year,
    fire_month,
    fire_day,
    report_date,
    size_ha,
    cause_standard,
    cause_source,
    fire_type
FROM raw_wildfires
WHERE fire_year IN (2022, 2023, 2024);

CREATE INDEX idx_wildfire_study_year_date
    ON fact_wildfire_2022_2024 (fire_year, report_date);

CREATE TABLE qa_air_quality_city_year AS
SELECT
    city,
    year,
    AVG(pm25_city_daily_avg) AS average_pm25,
    MAX(pm25_city_daily_max) AS maximum_pm25,
    COUNT(*) AS city_days
FROM fact_city_daily_pm25
GROUP BY city, year;

CREATE TABLE qa_wildfire_annual AS
SELECT
    fire_year AS year,
    COUNT(*) AS large_fire_count,
    SUM(size_ha) AS total_size_ha,
    MAX(size_ha) AS largest_fire_ha,
    COUNT(*) FILTER (WHERE report_date IS NULL) AS missing_report_dates
FROM fact_wildfire_2022_2024
GROUP BY fire_year;
