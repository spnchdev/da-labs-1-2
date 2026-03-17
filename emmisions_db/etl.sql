INSERT INTO postgres.dw.dim_geography (country_name, iso_code, is_developed_market)
SELECT DISTINCT country,
                iso_code,
                CASE WHEN iso_code IN ('USA', 'GBR', 'DEU', 'FRA', 'CAN', 'JPN', 'AUS') THEN TRUE ELSE FALSE END
FROM postgres.stage.raw_co2
WHERE iso_code IS NOT NULL
  AND iso_code != '';

