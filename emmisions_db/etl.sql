ALTER TABLE postgres.dw.dim_geography
    ADD CONSTRAINT uq_geo_iso UNIQUE (iso_code);
ALTER TABLE postgres.dw.dim_time
    ADD CONSTRAINT uq_time_year UNIQUE (year);
ALTER TABLE postgres.dw.fact_sustainability
    ADD CONSTRAINT uq_fact UNIQUE (geo_id, time_id);

INSERT INTO dw.dim_data_provider (provider_id, provider_name)
VALUES (1, 'Our World In Data (Merged)')
ON CONFLICT DO NOTHING;

INSERT INTO dw.dim_economic_status (status_id, income_level)
VALUES (1, 'High Income'),
       (2, 'Middle Income'),
       (3, 'Low Income'),
       (4, 'Unknown')
ON CONFLICT DO NOTHING;

INSERT INTO dw.dim_emission_category (category_id, emission_level)
VALUES (1, 'High Emission'),
       (2, 'Low Emission'),
       (3, 'Unknown')
ON CONFLICT DO NOTHING;

CREATE OR REPLACE PROCEDURE postgres.dw.load_dimensions()
    LANGUAGE plpgsql AS
$$
BEGIN
    INSERT INTO postgres.dw.dim_geography (country_name, iso_code, is_developed_market)
    SELECT DISTINCT TRIM(country)   AS country_name,
                    UPPER(iso_code) AS iso_code,
                    CASE
                        WHEN iso_code IN ('USA', 'GBR', 'DEU', 'FRA', 'CAN', 'JPN', 'AUS')
                            THEN TRUE
                        ELSE FALSE
                        END
    FROM postgres.stage.raw_co2
    WHERE iso_code IS NOT NULL
      AND iso_code != ''
    ON CONFLICT (iso_code) DO NOTHING;

    INSERT INTO postgres.dw.dim_time (year, decade, century, is_leap_year)
    SELECT DISTINCT year::INT,
                    (year::INT / 10) * 10 AS decade,
                    (year::INT / 100) + 1 AS century,
                    CASE
                        WHEN (year::INT % 4 = 0 AND year::INT % 100 != 0) OR (year::INT % 400 = 0)
                            THEN TRUE
                        ELSE FALSE
                        END
    FROM postgres.stage.raw_co2
    WHERE year IS NOT NULL
    ON CONFLICT (year) DO NOTHING;
END;
$$;

CREATE OR REPLACE PROCEDURE dw.load_facts()
    LANGUAGE plpgsql AS
$$
BEGIN
    INSERT INTO dw.fact_sustainability (geo_id, time_id, provider_id, status_id, category_id,
                                        poverty_ratio_pct, co2_per_capita, renewable_share_pct, gdp_per_capita)
    SELECT DISTINCT ON (g.geo_id, t.time_id) g.geo_id,
                                             t.time_id,
                                             1                                                           AS provider_id,
                                             COALESCE(
                                                     CASE
                                                         WHEN (c.gdp::NUMERIC / NULLIF(c.population::NUMERIC, 0)) > 15000
                                                             THEN 1
                                                         WHEN (c.gdp::NUMERIC / NULLIF(c.population::NUMERIC, 0)) > 4000
                                                             THEN 2
                                                         ELSE 3
                                                         END, 4
                                             )                                                           AS status_id,
                                             COALESCE(
                                                     CASE
                                                         WHEN c.co2_per_capita::NUMERIC > 5.0 THEN 1
                                                         WHEN c.co2_per_capita::NUMERIC <= 5.0 THEN 2
                                                         END, 3
                                             )                                                           AS category_id,
                                             COALESCE(NULLIF(p.headcount_ratio_international_povline, '')::NUMERIC,
                                                      0)                                                 AS poverty_ratio_pct,
                                             COALESCE(NULLIF(c.co2_per_capita, '')::NUMERIC, 0)          AS co2_per_capita,
                                             COALESCE(NULLIF(e.renewables_share_energy, '')::NUMERIC, 0) AS renewable_share_pct,
                                             COALESCE((NULLIF(c.gdp, '')::NUMERIC /
                                                       NULLIF(NULLIF(c.population, '')::NUMERIC, 0)),
                                                      0)                                                 AS gdp_per_capita
    FROM stage.raw_co2 c
             LEFT JOIN stage.raw_poverty p ON c.country = p.country AND c.year = p.year
             LEFT JOIN stage.raw_energy e ON c.iso_code = e.iso_code AND c.year = e.year
             JOIN dw.dim_geography g ON c.iso_code = g.iso_code
             JOIN dw.dim_time t ON c.year::INT = t.year
    WHERE c.iso_code IS NOT NULL
      AND c.iso_code != ''
    ORDER BY g.geo_id, t.time_id

    ON CONFLICT (geo_id, time_id) DO UPDATE SET status_id           = EXCLUDED.status_id,
                                                category_id         = EXCLUDED.category_id,
                                                poverty_ratio_pct   = EXCLUDED.poverty_ratio_pct,
                                                co2_per_capita      = EXCLUDED.co2_per_capita,
                                                renewable_share_pct = EXCLUDED.renewable_share_pct,
                                                gdp_per_capita      = EXCLUDED.gdp_per_capita;
END;
$$;

CALL postgres.dw.load_dimensions();
CALL postgres.dw.load_facts();
