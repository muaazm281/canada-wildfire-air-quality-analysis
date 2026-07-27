-- PostgreSQL schema for Canada Wildfire Smoke & Air Quality Risk Analytics.

DROP TABLE IF EXISTS qa_wildfire_annual CASCADE;
DROP TABLE IF EXISTS qa_air_quality_city_year CASCADE;
DROP TABLE IF EXISTS fact_wildfire_2022_2024 CASCADE;
DROP TABLE IF EXISTS fact_city_daily_pm25 CASCADE;
DROP TABLE IF EXISTS fact_air_quality_station_daily CASCADE;
DROP TABLE IF EXISTS dim_station CASCADE;
DROP TABLE IF EXISTS raw_wildfires CASCADE;
DROP TABLE IF EXISTS raw_stations CASCADE;
DROP TABLE IF EXISTS raw_naps_hourly CASCADE;

CREATE TABLE raw_naps_hourly (
    source_file TEXT NOT NULL,
    source_year INTEGER,
    pollutant TEXT,
    naps_id TEXT,
    observation_date DATE,
    start_time_local TIME,
    end_time_local TIME,
    concentration DOUBLE PRECISION,
    units TEXT,
    method_code TEXT
);

CREATE TABLE raw_stations (
    source_year INTEGER,
    naps_id TEXT,
    station_name TEXT,
    city TEXT,
    province TEXT,
    timezone_utc INTEGER,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    site_type TEXT,
    land_use TEXT,
    scale TEXT
);

CREATE TABLE raw_wildfires (
    nfdb_fire_id TEXT,
    source_agency TEXT,
    source_fire_id TEXT,
    fire_name TEXT,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    fire_year INTEGER,
    fire_month INTEGER,
    fire_day INTEGER,
    report_date DATE,
    size_ha DOUBLE PRECISION,
    cause_standard TEXT,
    cause_source TEXT,
    fire_type TEXT
);

CREATE INDEX idx_raw_naps_station_date
    ON raw_naps_hourly (naps_id, observation_date);
CREATE INDEX idx_raw_station_id
    ON raw_stations (naps_id);
CREATE INDEX idx_raw_wildfire_year_date
    ON raw_wildfires (fire_year, report_date);
