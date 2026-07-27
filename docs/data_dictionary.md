# Data Dictionary

## Core Analytical Tables

### `dim_station`

| Field | Description |
|---|---|
| `naps_id` | NAPS monitoring-station identifier stored as text |
| `station_name` | Published station name |
| `city` | Published station city, standardized in downstream analysis |
| `province` | Province or territory |
| `latitude`, `longitude` | Monitoring-station coordinates |
| `timezone_utc` | Published station UTC offset |
| `site_type`, `land_use`, `scale` | Station classification fields |

### `fact_air_quality_station_daily`

| Field | Description |
|---|---|
| `naps_id` | Station identifier |
| `observation_date` | Local observation date |
| `valid_hour_count` | Count of non-null hourly PM2.5 readings |
| `pm25_daily_avg` | Mean hourly PM2.5 for retained station-day |
| `pm25_daily_max` | Maximum hourly PM2.5 for retained station-day |

Station-days are retained only when `valid_hour_count >= 18`.

### `fact_city_daily_pm25`

| Field | Description |
|---|---|
| `observation_date` | Analysis date |
| `city`, `province` | Standardized location |
| `station_count` | Stations contributing to the city-day |
| `pm25_city_daily_avg` | Mean of retained station-day averages |
| `pm25_city_daily_max` | Maximum retained hourly value |
| `avg_valid_hours` | Average contributing hourly coverage |
| `city_latitude`, `city_longitude` | Mean station coordinates |
| `year`, `month_number`, `month_name`, `season` | Calendar attributes |

### `fact_wildfire_2022_2024`

| Field | Description |
|---|---|
| `nfdb_fire_id` | National Fire Database identifier |
| `source_agency`, `source_fire_id` | Source-system identifiers |
| `fire_name` | Published fire name |
| `latitude`, `longitude` | Fire point coordinates |
| `report_date` | Constructed/published report date |
| `fire_year`, `fire_month`, `fire_day` | Fire date components |
| `size_ha` | Reported area burned in hectares |
| `cause_standard`, `cause_source`, `fire_type` | Published classifications |

### `fact_city_daily_wildfire_context`

Includes all city-day PM2.5 fields plus:

| Field | Description |
|---|---|
| `nearby_fire_count` | Large fires within 500 km during the contextual window |
| `nearby_fire_area_ha` | Total hectares for nearby contextual fires |
| `nearest_fire_km` | Distance to nearest contextual large fire |
| `wildfire_context_flag` | 1 when at least one qualifying fire exists |

The contextual window includes the observation date and previous seven days.

### `fact_city_daily_analysis`

Adds the following weather fields:

| Field | Description |
|---|---|
| `temperature_2m_mean` | Daily mean temperature in Celsius |
| `temperature_2m_max` | Daily maximum temperature in Celsius |
| `temperature_2m_min` | Daily minimum temperature in Celsius |
| `precipitation_sum` | Daily precipitation in millimetres |
| `wind_speed_10m_max` | Daily maximum 10 m wind speed in km/h |
| `precipitation_day_flag` | 1 when precipitation is greater than zero |
| `weather_source` | Weather dataset/provider description |

## Reporting Definitions

- Elevated city-day: `pm25_city_daily_avg > 15 ug/m3`
- Nearby-fire context: at least one large fire within 500 km on the same day or
  previous seven days
- Seasonal mapping: winter (Dec-Feb), spring (Mar-May), summer (Jun-Aug), fall
  (Sep-Nov)

