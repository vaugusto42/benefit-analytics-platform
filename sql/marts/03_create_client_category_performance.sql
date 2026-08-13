--Which category represents most intrest and conversion efficiency to each client population 

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE BENEFIT_WH;
USE DATABASE BENEFIT_ANALYTICS;
USE SCHEMA MART;

CREATE OR REPLACE TABLE CLIENT_CATEGORY_PERFORMANCE AS

SELECT
    u.client_id,
    c.client_name,
    b.category,

    COUNT_IF(e.event_type = 'benefit_impression') AS impressions,
    COUNT_IF(e.event_type = 'benefit_click') AS clicks,
    COUNT_IF(e.event_type = 'coupon_redeemed') AS redemptions,

    COUNT(DISTINCT e.user_id) AS unique_users,

    ROUND(
        COUNT_IF(e.event_type = 'benefit_click')
        / NULLIF(
            COUNT_IF(e.event_type = 'benefit_impression'),
            0
        ),
        4
    ) AS ctr,

    ROUND(
        COUNT_IF(e.event_type = 'coupon_redeemed')
        / NULLIF(
            COUNT_IF(e.event_type = 'benefit_click'),
            0
        ),
        4
    ) AS click_to_redemption_rate

FROM BENEFIT_ANALYTICS.STAGING.STG_EVENTS e

INNER JOIN BENEFIT_ANALYTICS.STAGING.STG_USERS u
    ON e.user_id = u.user_id

INNER JOIN BENEFIT_ANALYTICS.STAGING.STG_CLIENTS c
    ON u.client_id = c.client_id

INNER JOIN BENEFIT_ANALYTICS.STAGING.STG_BENEFITS b
    ON e.benefit_id = b.benefit_id

GROUP BY
    u.client_id,
    c.client_name,
    b.category;