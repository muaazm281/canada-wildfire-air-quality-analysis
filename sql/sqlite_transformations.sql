DROP TABLE IF EXISTS dim_station;
DROP TABLE IF EXISTS fact_air_quality_station_daily;
DROP TABLE IF EXISTS fact_city_daily_pm25;
DROP TABLE IF EXISTS fact_wildfire_2022_2024;
DROP TABLE IF EXISTS qa_air_quality_city_year;
DROP TABLE IF EXISTS qa_wildfire_annual;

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
            WHEN INSTR(s.city, ' (') > 0 THEN SUBSTR(s.city, 1, INSTR(s.city, ' (') - 1)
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
    CAST(STRFTIME('%Y', observation_date) AS INTEGER) AS year,
    CAST(STRFTIME('%m', observation_date) AS INTEGER) AS month_number,
    CASE STRFTIME('%m', observation_date)
        WHEN '01' THEN 'January' WHEN '02' THEN 'February'
        WHEN '03' THEN 'March' WHEN '04' THEN 'April'
        WHEN '05' THEN 'May' WHEN '06' THEN 'June'
        WHEN '07' THEN 'July' WHEN '08' THEN 'August'
        WHEN '09' THEN 'September' WHEN '10' THEN 'October'
        WHEN '11' THEN 'November' ELSE 'December'
    END AS month_name,
    CASE
        WHEN CAST(STRFTIME('%m', observation_date) AS INTEGER) IN (12, 1, 2) THEN 'Winter'
        WHEN CAST(STRFTIME('%m', observation_date) AS INTEGER) IN (3, 4, 5) THEN 'Spring'
        WHEN CAST(STRFTIME('%m', observation_date) AS INTEGER) IN (6, 7, 8) THEN 'Summer'
        ELSE 'Fall'
    END AS season
FROM station_days
GROUP BY observation_date, city, province;

CREATE UNIQUE INDEX idx_city_daily_city_date
    ON fact_city_daily_pm25 (city, observation_date);

CREATE TABLE fact_wildfire_2022_2024 AS
SELECT *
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
    SUM(CASE WHEN report_date IS NULL THEN 1 ELSE 0 END) AS missing_report_dates
FROM fact_wildfire_2022_2024
GROUP BY fire_year;
