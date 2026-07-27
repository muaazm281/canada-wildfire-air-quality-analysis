# Wildfire Data Audit

## Source

Canadian National Fire Database large-fire point dataset, filtered to fire years
2022, 2023, and 2024.

## Records

- Study-period large-fire records: 1,925
- Key fields: fire identifier, source agency, report date, coordinates,
  hectares burned, cause, and fire type

## Checks Performed

1. Confirmed study-year filtering.
2. Reviewed missing report dates and coordinate fields.
3. Checked latitude and longitude signs and plausible Canadian ranges.
4. Summarized record count, total hectares, and largest fire by year.
5. Preserved raw source values before applying analytical corrections.

## Coordinate Correction

The published record `NL-2023-2023-603` contained a positive longitude that
placed it in Central Asia. The cleaned analytical table applies
`longitude = -ABS(longitude)` for this identifier. The raw table remains
unchanged for traceability.

## Contextual Matching

Each city-day is compared with fires reported:

- within 500 km of the city coordinates; and
- on the same day or during the previous seven days.

Distance is calculated in PostgreSQL using the Haversine formula. The result is
a proximity/timing indicator and should not be interpreted as a smoke-plume or
causal model.

## Audit Outcome

The cleaned table supports year, size, location, and proximity analysis. The
known longitude issue is documented and corrected only in the analysis layer.

