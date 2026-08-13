USE ROLE ACCOUNTADMIN;
USE WAREHOUSE BENEFIT_WH;
USE DATABASE BENEFIT_ANALYTICS;
USE SCHEMA STAGING;

CREATE OR REPLACE TABLE STG_CLIENTS AS
SELECT
    client_id,
    client_name,
    industry,
    region,
    contract_start_date
FROM BENEFIT_ANALYTICS.RAW.CLIENTS;

CREATE OR REPLACE TABLE STG_USERS AS
SELECT
    user_id,
    client_id,
    age_range,
    state,
    user_segment,
    created_at
FROM BENEFIT_ANALYTICS.RAW.USERS;

CREATE OR REPLACE TABLE STG_PARTNERS AS
SELECT
    partner_id,
    partner_name,
    category,
    coverage,
    partner_since
FROM BENEFIT_ANALYTICS.RAW.PARTNERS;

CREATE OR REPLACE TABLE STG_BENEFITS AS
SELECT
    benefit_id,
    partner_id,
    benefit_name,
    category,
    discount_pct,
    coverage,
    valid_from,
    valid_to,
    IFF(valid_to >= CURRENT_DATE(), TRUE, FALSE) AS is_active
FROM BENEFIT_ANALYTICS.RAW.BENEFITS;

CREATE OR REPLACE TABLE STG_EVENTS AS
SELECT
    event_id,
    user_id,
    benefit_id,
    event_type,
    event_timestamp,
    session_id,
    channel,
    CAST(event_timestamp AS DATE) AS event_date,
    DATE_PART('HOUR', event_timestamp) AS event_hour
FROM BENEFIT_ANALYTICS.RAW.EVENTS;

CREATE OR REPLACE TABLE STG_TRANSACTIONS AS
SELECT
    transaction_id,
    user_id,
    benefit_id,
    partner_id,
    transaction_timestamp,
    gross_amount,
    discount_amount,
    net_amount,
    CAST(transaction_timestamp AS DATE) AS transaction_date,
    ROUND(
        discount_amount / NULLIF(gross_amount, 0),
        4
    ) AS effective_discount_rate
FROM BENEFIT_ANALYTICS.RAW.TRANSACTIONS;