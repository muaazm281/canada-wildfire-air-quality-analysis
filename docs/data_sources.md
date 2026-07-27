# Data Sources

## National Air Pollution Surveillance Program

- Provider: Environment and Climate Change Canada
- Dataset: National Air Pollution Surveillance Program
- URL:
  <https://open.canada.ca/data/en/dataset/1b36a356-defd-4813-acea-47bc3abd859b>
- Files used: continuous hourly PM2.5 observations and monitoring-station
  metadata
- Period: 2022-2024
- Pollutant: Particulate Matter less than or equal to 2.5 micrometres (PM2.5)

The source archives, query descriptions, station files, and readme files are
retained locally under `data/raw/naps_batch_*`.

## Canadian National Fire Database

- Provider: Canadian Forest Service
- Dataset: National Fire Database large-fire point dataset
- URL: <https://cwfis.cfs.nrcan.gc.ca/ha/nfdb>
- File used: `NFDB_point_20260529_large_fires.txt`
- Fields used: identifiers, fire date, coordinates, hectares burned, cause,
  and fire type

The analysis filters the national file to fire years 2022, 2023, and 2024.

## Open-Meteo Historical Weather API

- Provider: Open-Meteo
- Dataset/model: Historical Weather API, ERA5
- URL: <https://open-meteo.com/en/docs/historical-weather-api>
- Grain: city-day
- Variables: mean/minimum/maximum 2 m temperature, precipitation sum, and
  maximum 10 m wind speed
- Period: 2022-2024

Weather is collected by `python/download_weather.py` using average city
coordinates from the air-quality analytical table.

## Geographic Scope

Calgary, Edmonton, Halifax, Montreal, Ottawa, Toronto, Vancouver, and Winnipeg.

## Reuse Notes

Large source files are excluded from Git. Reproduction requires downloading the
public files above and loading them into the raw PostgreSQL tables defined in
`sql/postgresql_schema.sql`.

