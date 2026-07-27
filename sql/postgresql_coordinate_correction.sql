-- Correct one impossible positive Canadian longitude in the cleaned layer.
-- The raw source table remains unchanged for traceability.

UPDATE fact_wildfire_2022_2024
SET longitude = -ABS(longitude)
WHERE nfdb_fire_id = 'NL-2023-2023-603'
  AND longitude > 0;

SELECT
    nfdb_fire_id,
    source_agency,
    fire_name,
    latitude,
    longitude
FROM fact_wildfire_2022_2024
WHERE nfdb_fire_id = 'NL-2023-2023-603';
