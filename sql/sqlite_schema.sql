PRAGMA journal_mode = WAL;

DROP TABLE IF EXISTS raw_naps_hourly;
DROP TABLE IF EXISTS raw_stations;
DROP TABLE IF EXISTS raw_wildfires;

CREATE TABLE raw_naps_hourly (
    source_file TEXT NOT NULL,
    source_year INTEGER,
    pollutant TEXT,
    naps_id TEXT,
    observation_date TEXT,
    start_time_local TEXT,
    end_time_local TEXT,
    concentration REAL,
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
    latitude REAL,
    longitude REAL,
    site_type TEXT,
    land_use TEXT,
    scale TEXT
);

CREATE TABLE raw_wildfires (
    nfdb_fire_id TEXT,
    source_agency TEXT,
    source_fire_id TEXT,
    fire_name TEXT,
    latitude REAL,
    longitude REAL,
    fire_year INTEGER,
    fire_month INTEGER,
    fire_day INTEGER,
    report_date TEXT,
    size_ha REAL,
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
