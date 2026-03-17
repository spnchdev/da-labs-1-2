DROP SCHEMA IF EXISTS dw CASCADE;
CREATE SCHEMA dw;

CREATE TABLE dw.dim_geography
(
    geo_id              SERIAL PRIMARY KEY,
    country_name        VARCHAR(255),
    iso_code            VARCHAR(10),
    region              VARCHAR(100) DEFAULT 'Unknown',
    is_developed_market BOOLEAN      DEFAULT FALSE
);

CREATE TABLE dw.dim_time
(
    time_id      SERIAL PRIMARY KEY,
    year         INT,
    decade       INT,
    century      INT,
    is_leap_year BOOLEAN
);

CREATE TABLE dw.dim_data_provider
(
    provider_id      SERIAL PRIMARY KEY,
    provider_name    VARCHAR(100),
    source_url       VARCHAR(255),
    update_frequency VARCHAR(50),
    trust_score      INT
);

CREATE TABLE dw.dim_economic_status
(
    status_id             SERIAL PRIMARY KEY,
    income_level          VARCHAR(50),
    gdp_range_description VARCHAR(255),
    investment_priority   VARCHAR(100)
);

CREATE TABLE dw.dim_emission_category
(
    category_id    SERIAL PRIMARY KEY,
    emission_level VARCHAR(50),
    policy_action  VARCHAR(255),
    health_risk    VARCHAR(50)
);

CREATE TABLE dw.fact_sustainability
(
    fact_id             SERIAL PRIMARY KEY,
    geo_id              INT REFERENCES dw.dim_geography (geo_id),
    time_id             INT REFERENCES dw.dim_time (time_id),
    provider_id         INT REFERENCES dw.dim_data_provider (provider_id),
    status_id           INT REFERENCES dw.dim_economic_status (status_id),
    category_id         INT REFERENCES dw.dim_emission_category (category_id),

    poverty_ratio_pct   NUMERIC,
    co2_per_capita      NUMERIC,
    renewable_share_pct NUMERIC,
    gdp_per_capita      NUMERIC
);