USE ROLE ACCOUNTADMIN;
USE WAREHOUSE BENEFIT_WH;
USE DATABASE BENEFIT_ANALYTICS;
USE SCHEMA RAW;

CREATE TABLE IF NOT EXISTS CLIENTS (
    client_id STRING,
    client_name STRING,
    industry STRING,
    region STRING,
    contract_start_date DATE
);

CREATE TABLE IF NOT EXISTS USERS (
    user_id STRING,
    client_id STRING,
    age_range STRING,
    state STRING,
    user_segment STRING,
    created_at DATE
);

CREATE TABLE IF NOT EXISTS PARTNERS (
    partner_id STRING,
    partner_name STRING,
    category STRING,
    coverage STRING,
    partner_since DATE
);

CREATE TABLE IF NOT EXISTS BENEFITS (
    benefit_id STRING,
    partner_id STRING,
    benefit_name STRING,
    category STRING,
    discount_pct FLOAT,
    coverage STRING,
    valid_from DATE,
    valid_to DATE
);

CREATE TABLE IF NOT EXISTS EVENTS (
    event_id STRING,
    user_id STRING,
    benefit_id STRING,
    event_type STRING,
    event_timestamp TIMESTAMP,
    session_id STRING,
    channel STRING
);

CREATE TABLE IF NOT EXISTS TRANSACTIONS (
    transaction_id STRING,
    user_id STRING,
    benefit_id STRING,
    partner_id STRING,
    transaction_timestamp TIMESTAMP,
    gross_amount FLOAT,
    discount_amount FLOAT,
    net_amount FLOAT
);