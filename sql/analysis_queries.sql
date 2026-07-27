-- PostgreSQL starter queries for the cleaned city_day_analysis table.
-- Run these after the Power Query output is loaded into SQL.

-- 1. Cities with the most poor-air-quality days.
SELECT
    city,
    province,
    SUM(poor_air_quality_flag) AS poor_air_quality_days,
    ROUND(AVG(pm25_daily_avg_ug_m3), 2) AS average_pm25_ug_m3
FROM city_day_analysis
GROUP BY city, province
ORDER BY poor_air_quality_days DESC, average_pm25_ug_m3 DESC;

-- 2. Monthly PM2.5 trend by city.
SELECT
    city,
    province,
    DATE_TRUNC('month', observation_date)::DATE AS month_start,
    ROUND(AVG(pm25_daily_avg_ug_m3), 2) AS average_pm25_ug_m3,
    ROUND(MAX(pm25_daily_max_ug_m3), 2) AS peak_pm25_ug_m3,
    SUM(poor_air_quality_flag) AS poor_air_quality_days
FROM city_day_analysis
WHERE pm25_daily_avg_ug_m3 IS NOT NULL
GROUP BY city, province, DATE_TRUNC('month', observation_date)::DATE
ORDER BY month_start, city;

-- 3. Compare PM2.5 on wildfire-context versus other days.
SELECT
    city,
    province,
    wildfire_context_flag,
    COUNT(*) AS days,
    ROUND(AVG(pm25_daily_avg_ug_m3), 2) AS average_pm25_ug_m3,
    ROUND(MAX(pm25_daily_max_ug_m3), 2) AS peak_pm25_ug_m3
FROM city_day_analysis
WHERE pm25_daily_avg_ug_m3 IS NOT NULL
GROUP BY city, province, wildfire_context_flag
ORDER BY city, wildfire_context_flag DESC;

-- 4. Weather conditions on poor-air-quality days.
SELECT
    city,
    province,
    ROUND(AVG(mean_temperature_c), 1) AS avg_temperature_c,
    ROUND(AVG(wind_speed_kmh), 1) AS avg_wind_speed_kmh,
    ROUND(AVG(precipitation_mm), 1) AS avg_precipitation_mm,
    SUM(poor_air_quality_flag) AS poor_air_quality_days
FROM city_day_analysis
WHERE poor_air_quality_flag = 1
GROUP BY city, province
ORDER BY poor_air_quality_days DESC;

-- 5. Check that the city-day table has only one row for each city and date.
SELECT
    city,
    observation_date,
    COUNT(*) AS duplicate_count
FROM city_day_analysis
GROUP BY city, observation_date
HAVING COUNT(*) > 1;
