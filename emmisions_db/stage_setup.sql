DROP SCHEMA IF EXISTS stage CASCADE;
CREATE SCHEMA stage;

CREATE TABLE stage.raw_co2
(
    country            TEXT,
    year               TEXT,
    iso_code           TEXT,
    population         TEXT,
    gdp                TEXT,
    co2                TEXT,
    co2_per_capita     TEXT,
    coal_co2           TEXT,
    gas_co2            TEXT,
    oil_co2            TEXT,
    cement_co2         TEXT,
    flaring_co2        TEXT,
    other_industry_co2 TEXT
);

CREATE TABLE stage.raw_energy
(
    country                 TEXT,
    year                    TEXT,
    iso_code                TEXT,
    renewables_share_energy TEXT,
    fossil_share_energy     TEXT,
    nuclear_share_energy    TEXT,
    coal_share_energy       TEXT,
    gas_share_energy        TEXT,
    oil_share_energy        TEXT,
    renewables_consumption  TEXT,
    fossil_fuel_consumption TEXT
);

CREATE TABLE stage.raw_poverty
(
    country                                  TEXT,
    year                                     TEXT,
    reporting_level                          TEXT,
    welfare_type                             TEXT,
    headcount_ratio_international_povline    TEXT,
    headcount_ratio_lower_mid_income_povline TEXT,
    headcount_ratio_upper_mid_income_povline TEXT,
    headcount_international_povline          TEXT,
    headcount_lower_mid_income_povline       TEXT,
    headcount_upper_mid_income_povline       TEXT
);