# Data Quality Log

## Summary

The project keeps raw source values separate from cleaned analytical values and
documents decisions that could materially affect interpretation.

## Air-Quality Checks

- Reviewed 780,360 hourly PM2.5 rows from 2022 through 2024.
- Found no duplicate station-date-hour-pollutant keys.
- Found no negative PM2.5 concentrations.
- Stored `naps_id` as text to preserve leading zeroes.
- Required at least 18 valid hourly readings before retaining a station-day.
- Retained 31,399 station-days and produced 8,488 city-days.
- Standardized published city labels, including Metro Vancouver and labels
  containing province abbreviations.

## Peak PM2.5 Value

A 976 ug/m3 hourly PM2.5 reading was retained and flagged as a possible anomaly.
There was not enough evidence to silently delete a published observation. Daily
averages and the 18-hour coverage rule reduce the influence of a single hourly
value, while the peak remains visible for transparent QA.

## Wildfire Checks

- Analyzed 1,925 large-fire records from 2022 through 2024.
- Checked coordinate completeness and plausible Canadian coordinate ranges.
- Preserved raw source coordinates before corrections.
- Identified `NL-2023-2023-603` with an impossible positive longitude.
- Corrected only the analytical longitude to `-ABS(longitude)`, moving the
  point from Central Asia to Newfoundland and Labrador.

## Weather Checks

- Collected 8,768 city-day weather rows from Open-Meteo ERA5.
- Matched weather to all 8,488 air-quality city-days.
- Used consistent Celsius, millimetre, and km/h units.

## Analytical Guardrails

- The 500 km and seven-day fire rule is a contextual indicator.
- It does not model wind direction, smoke transport, plume height, or
  atmospheric dispersion.
- Weather and wildfire results are descriptive associations, not causal
  estimates.
- The 15 ug/m3 elevated-day threshold supports portfolio comparison and is not
  individual medical guidance.

