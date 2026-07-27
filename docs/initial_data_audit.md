# Initial Air-Quality Data Audit

## Files Reviewed

Three NAPS continuous PM2.5 exports covering 2022, 2023, and 2024, along with
their station metadata and query descriptions.

## Structure

- Raw hourly rows: 780,360
- Primary business key: station, date, hour, pollutant
- Station identifiers: text values with leading zeroes
- Primary measurement: hourly PM2.5 concentration
- Station geography: joined from NAPS station metadata

## Checks Performed

1. Confirmed the expected pollutant and annual coverage.
2. Checked column names, types, and date/hour parsing.
3. Verified that station identifiers retained leading zeroes.
4. Tested the business key for duplicate hourly rows.
5. Checked for negative concentrations.
6. Reviewed null concentration frequency and hourly coverage.
7. Joined station name, city, province, latitude, and longitude.
8. Compared Power Query daily summaries with Excel pivot-table QA.

## Daily Coverage Rule

Station-day averages are calculated only when at least 18 non-null hourly PM2.5
readings are available. This balances daily representativeness with the need to
retain days that have limited missing observations.

## City Aggregation

Retained station-day averages are aggregated to city-day values. The method
gives each retained monitoring station equal weight within a city-day and does
not attempt population weighting.

## Audit Outcome

- No duplicate station-date-hour-pollutant keys found
- No negative concentrations found
- 31,399 station-days retained
- 8,488 city-days produced
- One 976 ug/m3 hourly reading retained and flagged for transparent review

