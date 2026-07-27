-- Join daily weather to the city PM2.5 and wildfire-context analysis table.

DROP TABLE IF EXISTS fact_city_daily_analysis CASCADE;

CREATE TABLE fact_city_daily_analysis AS
SELECT
    c.*,
    w.temperature_2m_mean,
    w.temperature_2m_max,
    w.temperature_2m_min,
    w.precipitation_sum,
    w.wind_speed_10m_max,
    CASE WHEN w.precipitation_sum > 0 THEN 1 ELSE 0 END
        AS precipitation_day_flag,
    w.source AS weather_source
FROM fact_city_daily_wildfire_context AS c
LEFT JOIN raw_weather_daily AS w
  ON c.city = w.city
 AND c.observation_date = w.weather_date;

ALTER TABLE fact_city_daily_analysis
    ADD PRIMARY KEY (city, observation_date);

CREATE INDEX idx_city_daily_analysis_date
    ON fact_city_daily_analysis (observation_date);

SELECT
    COUNT(*) AS analysis_rows,
    COUNT(temperature_2m_mean) AS matched_weather_rows,
    COUNT(*) - COUNT(temperature_2m_mean) AS unmatched_weather_rows
FROM fact_city_daily_analysis;

