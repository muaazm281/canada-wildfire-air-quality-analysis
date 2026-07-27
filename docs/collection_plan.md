# Data Collection Plan

## Objective

Collect public Canadian air-quality, wildfire, station-geography, and weather
data for an analysis of PM2.5 patterns from 2022 through 2024.

## Study Scope

- Cities: Calgary, Edmonton, Halifax, Montreal, Ottawa, Toronto, Vancouver,
  and Winnipeg
- Period: January 1, 2022 through December 31, 2024
- Air-quality measure: hourly and daily PM2.5
- Wildfire scope: National Fire Database large-fire records
- Weather measures: daily temperature, precipitation, and maximum wind speed

## Collection Steps

1. Download continuous PM2.5 results from the National Air Pollution
   Surveillance Program for 2022, 2023, and 2024.
2. Retain the NAPS query descriptions, station files, source archives, and
   readme files for traceability.
3. Download the Canadian National Fire Database large-fire point dataset and
   associated metadata.
4. Use the Open-Meteo Historical Weather API to retrieve ERA5 daily values for
   the eight study cities.
5. Store untouched downloads under `data/raw/`.
6. Load standardized extracts into PostgreSQL raw tables before applying any
   analytical corrections.

## Storage Rules

- Preserve raw values and source filenames.
- Keep corrected values in analytical tables, not raw tables.
- Record collection date, source URL, coverage, and relevant filters.
- Exclude large raw and processed data files from Git while keeping download
  instructions and reproducible scripts.

## Expected Outputs

- Hourly PM2.5 raw table
- Monitoring-station dimension
- Large-fire raw and analytical tables
- Daily city weather table
- Station-day, city-day, wildfire-context, and final analysis fact tables

