USE ROLE ACCOUNTADMIN;
USE WAREHOUSE BENEFIT_WH;
USE DATABASE BENEFIT_ANALYTICS;
USE SCHEMA MART;

CREATE OR REPLACE TABLE PARTNER_PERFORMANCE AS

WITH event_metrics AS (
    SELECT
        b.partner_id,

        COUNT(DISTINCT e.user_id) AS unique_users,

        COUNT_IF(e.event_type = 'benefit_impression') AS impressions,
        COUNT_IF(e.event_type = 'benefit_view') AS views,
        COUNT_IF(e.event_type = 'benefit_click') AS clicks,
        COUNT_IF(e.event_type = 'coupon_generated') AS coupons_generated,
        COUNT_IF(e.event_type = 'coupon_redeemed') AS coupons_redeemed

    FROM BENEFIT_ANALYTICS.STAGING.STG_EVENTS e

    INNER JOIN BENEFIT_ANALYTICS.STAGING.STG_BENEFITS b
        ON e.benefit_id = b.benefit_id

    GROUP BY b.partner_id
),

transaction_metrics AS (
    SELECT
        partner_id,

        COUNT(*) AS transactions,
        COUNT(DISTINCT user_id) AS buyers,

        ROUND(SUM(gross_amount), 2) AS gmv,
        ROUND(AVG(gross_amount), 2) AS avg_ticket

    FROM BENEFIT_ANALYTICS.STAGING.STG_TRANSACTIONS

    GROUP BY partner_id
)

SELECT
    p.partner_id,
    p.partner_name,
    p.category,
    p.coverage,

    COALESCE(em.unique_users, 0) AS unique_users,

    COALESCE(em.impressions, 0) AS impressions,
    COALESCE(em.views, 0) AS views,
    COALESCE(em.clicks, 0) AS clicks,
    COALESCE(em.coupons_generated, 0) AS coupons_generated,
    COALESCE(em.coupons_redeemed, 0) AS coupons_redeemed,

    COALESCE(tm.transactions, 0) AS transactions,
    COALESCE(tm.buyers, 0) AS buyers,
    COALESCE(tm.gmv, 0) AS gmv,
    COALESCE(tm.avg_ticket, 0) AS avg_ticket,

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

FROM BENEFIT_ANALYTICS.STAGING.STG_PARTNERS p

LEFT JOIN event_metrics em
    ON p.partner_id = em.partner_id

LEFT JOIN transaction_metrics tm
    ON p.partner_id = tm.partner_id;