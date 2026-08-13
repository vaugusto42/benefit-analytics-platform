USE ROLE ACCOUNTADMIN;
USE WAREHOUSE BENEFIT_WH;
USE DATABASE BENEFIT_ANALYTICS;
USE SCHEMA MART;

CREATE OR REPLACE TABLE CLIENT_PERFORMANCE AS

WITH event_metrics AS (
    SELECT
        u.client_id,

        COUNT_IF(e.event_type = 'benefit_impression') AS impressions,
        COUNT_IF(e.event_type = 'benefit_view') AS views,
        COUNT_IF(e.event_type = 'benefit_click') AS clicks,
        COUNT_IF(e.event_type = 'coupon_generated') AS coupons_generated,
        COUNT_IF(e.event_type = 'coupon_redeemed') AS coupons_redeemed,

        COUNT(DISTINCT e.user_id) AS engaged_users

    FROM BENEFIT_ANALYTICS.STAGING.STG_EVENTS e
    INNER JOIN BENEFIT_ANALYTICS.STAGING.STG_USERS u
        ON e.user_id = u.user_id

    GROUP BY u.client_id
),

transaction_metrics AS (
    SELECT
        u.client_id,

        COUNT(*) AS transactions,
        COUNT(DISTINCT t.user_id) AS buyers,

        ROUND(SUM(t.gross_amount), 2) AS gmv,
        ROUND(SUM(t.discount_amount), 2) AS discount_value,
        ROUND(SUM(t.net_amount), 2) AS net_revenue

    FROM BENEFIT_ANALYTICS.STAGING.STG_TRANSACTIONS t
    INNER JOIN BENEFIT_ANALYTICS.STAGING.STG_USERS u
        ON t.user_id = u.user_id

    GROUP BY u.client_id
),

user_base AS (
    SELECT
        client_id,
        COUNT(DISTINCT user_id) AS total_users

    FROM BENEFIT_ANALYTICS.STAGING.STG_USERS

    GROUP BY client_id
)

SELECT
    c.client_id,
    c.client_name,
    c.industry,
    c.region,

    ub.total_users,

    COALESCE(em.engaged_users, 0) AS engaged_users,
    COALESCE(tm.buyers, 0) AS buyers,

    COALESCE(em.impressions, 0) AS impressions,
    COALESCE(em.views, 0) AS views,
    COALESCE(em.clicks, 0) AS clicks,
    COALESCE(em.coupons_generated, 0) AS coupons_generated,
    COALESCE(em.coupons_redeemed, 0) AS coupons_redeemed,

    COALESCE(tm.transactions, 0) AS transactions,
    COALESCE(tm.gmv, 0) AS gmv,
    COALESCE(tm.discount_value, 0) AS discount_value,
    COALESCE(tm.net_revenue, 0) AS net_revenue,

    ROUND(
        COALESCE(em.engaged_users, 0)
        / NULLIF(ub.total_users, 0),
        4
    ) AS engagement_rate,

    ROUND(
        COALESCE(tm.buyers, 0)
        / NULLIF(ub.total_users, 0),
        4
    ) AS buyer_penetration,

    ROUND(
        COALESCE(em.clicks, 0)
        / NULLIF(em.impressions, 0),
        4
    ) AS ctr,

    ROUND(
        COALESCE(em.coupons_redeemed, 0)
        / NULLIF(em.coupons_generated, 0),
        4
    ) AS redemption_rate

FROM BENEFIT_ANALYTICS.STAGING.STG_CLIENTS c

LEFT JOIN user_base ub
    ON c.client_id = ub.client_id

LEFT JOIN event_metrics em
    ON c.client_id = em.client_id

LEFT JOIN transaction_metrics tm
    ON c.client_id = tm.client_id;