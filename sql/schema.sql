-- Starter schema for Canada Wildfire Smoke & Air Quality Risk Analytics.
-- Adjust column names after the real datasets are downloaded and inspected.

CREATE TABLE monitoring_stations (
    station_id VARCHAR(50) PRIMARY KEY,
    station_name VARCHAR(255),
    city VARCHAR(100),
    province VARCHAR(100),
    latitude DECIMAL(9, 6),
    longitude DECIMAL(9, 6)
);

CREATE TABLE air_quality_observations (
    observation_id INTEGER PRIMARY KEY,
    station_id VARCHAR(50),
    observation_datetime TIMESTAMP,
    observation_date DATE,
    aqhi_value DECIMAL(5, 2),
    aqhi_category VARCHAR(50),
    pm25 DECIMAL(10, 4),
    pm10 DECIMAL(10, 4),
    ozone DECIMAL(10, 4),
    no2 DECIMAL(10, 4),
    FOREIGN KEY (station_id) REFERENCES monitoring_stations(station_id)
);

CREATE TABLE wildfire_events (
    fire_id VARCHAR(50) PRIMARY KEY,
    fire_name VARCHAR(255),
    province VARCHAR(100),
    start_date DATE,
    end_date DATE,
    latitude DECIMAL(9, 6),
    longitude DECIMAL(9, 6),
    area_burned_hectares DECIMAL(14, 2),
    fire_status VARCHAR(100)
);

CREATE TABLE weather_daily (
    weather_id INTEGER PRIMARY KEY,
    station_id VARCHAR(50),
    weather_date DATE,
    mean_temperature_c DECIMAL(6, 2),
    max_temperature_c DECIMAL(6, 2),
    min_temperature_c DECIMAL(6, 2),
    precipitation_mm DECIMAL(8, 2),
    wind_speed_kmh DECIMAL(8, 2),
    relative_humidity_pct DECIMAL(6, 2),
    FOREIGN KEY (station_id) REFERENCES monitoring_stations(station_id)
);

-- Final dashboard table. One row per city and calendar date.
-- Load this only after documenting the Power Query transformations.
CREATE TABLE city_day_analysis (
    city_date_key VARCHAR(150) PRIMARY KEY,
    observation_date DATE NOT NULL,
    city VARCHAR(100) NOT NULL,
    province VARCHAR(100) NOT NULL,
    station_count INTEGER,
    pm25_daily_avg_ug_m3 DECIMAL(10, 4),
    pm25_daily_max_ug_m3 DECIMAL(10, 4),
    poor_air_quality_flag INTEGER NOT NULL DEFAULT 0,
    season VARCHAR(10),
    mean_temperature_c DECIMAL(6, 2),
    wind_speed_kmh DECIMAL(8, 2),
    precipitation_mm DECIMAL(8, 2),
    wildfire_context_flag INTEGER NOT NULL DEFAULT 0,
    fire_count_context INTEGER NOT NULL DEFAULT 0,
    source_note VARCHAR(500),
    UNIQUE (city, observation_date)
);
