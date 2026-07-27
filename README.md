# Canada Wildfire Smoke & Air Quality Analytics

## Project Overview

Wildfire smoke can quickly disrupt public health, outdoor activity, and daily
life across Canada. Public air-quality, wildfire, and weather data are
available, but they are stored in separate systems and do not directly explain
where and when risk is greatest.

This end-to-end analytics project combines hourly PM2.5 observations, large-fire
records, station geography, and historical weather for eight Canadian cities
from 2022 through 2024. The result is a PostgreSQL analytical model and a
six-page Power BI report that compares locations, seasons, wildfire context,
and weather conditions.

## Portfolio Outputs

- [View the complete six-page dashboard PDF](powerbi/Canada_Wildfire_Air_Quality_Dashboard_Portfolio.pdf)
- [Open the Power BI report](powerbi/Canada_Wildfire_Air_Quality_Dashboard.pbix)
- [Review the Excel and Power Query workbook](excel/Canada_Wildfire_Air_Quality_Analysis.xlsx)
- [Explore the PostgreSQL analysis queries](sql/analysis_queries.sql)
- [Read the data-quality log](docs/data_quality_log.md)

## Dashboard Preview

### National Overview

![National overview dashboard](powerbi/screenshots/01_national_overview.png)

### Wildfire Proximity

![Wildfire proximity dashboard](powerbi/screenshots/02_wildfire_impact.png)

### Geographic Patterns

![Geographic patterns dashboard](powerbi/screenshots/03_geographic_patterns.png)

### Key Insights

![Key insights and recommendations dashboard](powerbi/screenshots/06_key_insights.png)

## Main Question

How did PM2.5 vary across major Canadian cities from 2022 to 2024, and what
patterns were associated with large-fire proximity, season, and weather?

## Scope

- Cities: Calgary, Edmonton, Halifax, Montreal, Ottawa, Toronto, Vancouver, and
  Winnipeg
- Period: January 1, 2022 through December 31, 2024
- Main air-quality measure: daily PM2.5 concentration
- Elevated city-day: city-level daily PM2.5 above 15 ug/m3
- Wildfire-context day: at least one large fire reported within 500 km on the
  same day or during the previous seven days
- Weather variables: mean/minimum/maximum temperature, precipitation, and
  maximum 10 m wind speed

The wildfire-context indicator measures proximity and timing. It does not prove
that a particular fire caused a city's PM2.5 reading.

## Data Sources

- [National Air Pollution Surveillance Program](https://open.canada.ca/data/en/dataset/1b36a356-defd-4813-acea-47bc3abd859b):
  hourly PM2.5 observations and monitoring-station metadata
- [Canadian National Fire Database](https://cwfis.cfs.nrcan.gc.ca/ha/nfdb):
  large-fire locations, report dates, and hectares burned
- [Open-Meteo Historical Weather API](https://open-meteo.com/en/docs/historical-weather-api):
  ERA5 daily city-level weather estimates

## Data Pipeline

1. Reviewed and validated the raw NAPS files in Excel.
2. Used Power Query to combine yearly files, standardize fields, enforce data
   types, join station geography, and create station-day and city-day tables.
3. Loaded raw air-quality, station, wildfire, and weather data into PostgreSQL.
4. Used SQL to apply the 18-valid-hour daily coverage rule, aggregate PM2.5,
   calculate geodesic wildfire proximity, and join daily weather.
5. Used Python to collect 8,768 daily weather records from the Open-Meteo API.
6. Built a relational Power BI model with a shared date dimension, DAX
   measures, slicers, maps, comparisons, and an executive insights page.

## Data Quality Checks

- 780,360 raw hourly PM2.5 rows reviewed across three years
- No duplicate station-date-hour-pollutant keys found
- No negative PM2.5 concentrations found
- 31,399 station-days retained after requiring at least 18 valid hourly readings
- 8,488 city-days produced for analysis
- 1,925 large-fire records analyzed
- 8,768 weather rows collected, with weather matched to all 8,488 city-days
- One published Newfoundland and Labrador fire longitude had an incorrect
  positive sign; the raw value was preserved and the cleaned analytical value
  was corrected and documented
- A 976 ug/m3 hourly PM2.5 value was retained but flagged as a possible anomaly
  rather than silently removed

## Dashboard Pages

1. **National Overview** - KPIs and monthly PM2.5 trends by city and year
2. **Wildfire Impact** - comparison of city-days with and without nearby-fire
   context
3. **Geographic Patterns** - city air-quality and large-fire maps
4. **City & Seasonal** - elevated-day rankings and city-by-season matrix
5. **Weather Relationships** - PM2.5 comparisons across wind, precipitation,
   and temperature conditions
6. **Key Insights** - findings, recommendations, and analytical limitations

## Key Findings

- 2023 had the highest city-level average PM2.5 at 10.18 ug/m3 and the greatest
  large-fire area at approximately 17.57 million hectares.
- City-days with nearby-fire context averaged 13.91 ug/m3, compared with
  7.26 ug/m3 without nearby-fire context, a 91.5% difference.
- Edmonton had the highest three-year city average at approximately
  12.69 ug/m3.
- Summer had the highest seasonal city-day average at 10.35 ug/m3.
- PM2.5 averages were lower on high-wind days than low-wind days and slightly
  lower on precipitation days than dry days.

These are descriptive associations. Seasonal overlap and unmodelled smoke
transport mean they should not be interpreted as causal estimates.

## Tools Demonstrated

- **Excel:** initial review, validation, pivot-table QA, and summary checks
- **Power Query:** file combination, cleaning, type enforcement, joins, and
  date features
- **Python:** reproducible API collection and CSV generation
- **PostgreSQL:** schema design, transformations, joins, geospatial distance
  calculations, QA queries, and analytical tables
- **Power BI:** data modelling, DAX, interactive visuals, maps, slicers, report
  theming, and insight communication

## Repository Structure

```text
canada_air_quality_project/
  data/
    raw/                 # Source instructions; large raw files excluded from Git
    processed/           # Local database/import files excluded from Git
  docs/                  # Sources, dictionary, audits, and quality log
  excel/                 # Excel and Power Query workbook
  powerbi/
    screenshots/         # Exported report-page images
    Canada_Wildfire_Air_Quality_Dashboard.pbix
    Canada_Wildfire_Air_Quality_Dashboard_Portfolio.pdf
    canada_wildfire_air_quality_theme.json
  python/                # Weather API and database utility scripts
  sql/                   # PostgreSQL and SQLite schemas/transformations
  README.md
```

## Reproducing the Analysis

1. Download the public source files described in `docs/data_sources.md`.
2. Run `sql/postgresql_schema.sql` and load the raw tables.
3. Run `sql/postgresql_transformations.sql`.
4. Run `sql/postgresql_coordinate_correction.sql`.
5. Run `sql/postgresql_city_wildfire_context.sql`.
6. Run `python/download_weather.py` and load the resulting weather CSV.
7. Run `sql/postgresql_weather_schema.sql` and
   `sql/postgresql_weather_join.sql`.
8. Refresh the Power BI file using the local PostgreSQL connection.

## Limitations

- The study covers eight cities and three years, not every Canadian community.
- City averages depend on available NAPS station coverage.
- ERA5 weather values are modelled city-level estimates rather than individual
  station observations.
- The 500 km/seven-day wildfire rule does not model wind direction, smoke
  dispersion, or atmospheric transport.
- The analysis supports descriptive decision-making, not medical advice,
  emergency guidance, or causal attribution.
