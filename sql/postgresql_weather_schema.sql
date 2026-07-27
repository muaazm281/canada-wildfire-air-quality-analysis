-- Raw daily weather table populated from the Open-Meteo ERA5 CSV export.

DROP TABLE IF EXISTS raw_weather_daily CASCADE;

CREATE TABLE raw_weather_daily (
    city TEXT NOT NULL,
    weather_date DATE NOT NULL,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    timezone TEXT,
    temperature_2m_mean DOUBLE PRECISION,
    temperature_2m_max DOUBLE PRECISION,
    temperature_2m_min DOUBLE PRECISION,
    precipitation_sum DOUBLE PRECISION,
    wind_speed_10m_max DOUBLE PRECISION,
    source TEXT,
    PRIMARY KEY (city, weather_date)
);

