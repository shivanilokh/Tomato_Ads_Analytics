
-- TOMATO ADS ANALYTICS
-- Star schema: dimensions and fact tables
-- Grain: one row per order attempt, click, campaign-day impression,
-- and city-day-platform-app-version session.

CREATE OR REPLACE TABLE dim_restaurants AS
SELECT
    restaurant_id,
    name,
    CASE
        WHEN city = 'Bangalore' THEN 'Bengaluru'
        WHEN city = 'Bombay' THEN 'Mumbai'
        WHEN city = 'Calcutta' THEN 'Kolkata'
        WHEN city = 'New Delhi' THEN 'Delhi'
        ELSE city
    END AS city,
    cuisine,
    rating,
    avg_item_price,
    onboarded_at
FROM stg_restaurants;

CREATE OR REPLACE TABLE dim_campaigns AS
SELECT
    campaign_id,
    restaurant_id,
    start_date,
    end_date,
    cpc_bid_inr,
    daily_budget_inr,
    objective
FROM stg_campaigns;

CREATE OR REPLACE TABLE dim_calendar AS
SELECT
    date,
    city,
    rain_mm,
    is_festival,
    festival_name
FROM stg_calendar;

-- Each order attempt gets its own analytical key.
CREATE OR REPLACE TABLE fact_orders AS
SELECT
    ROW_NUMBER() OVER () AS order_attempt_key,
    order_id,
    restaurant_id,
    customer_id,
    CASE
        WHEN city = 'Bangalore' THEN 'Bengaluru'
        WHEN city = 'Bombay' THEN 'Mumbai'
        WHEN city = 'Calcutta' THEN 'Kolkata'
        WHEN city = 'New Delhi' THEN 'Delhi'
        ELSE city
    END AS city,
    order_ts,
    platform,
    app_version,
    payment_method,
    items_value_inr,
    delivery_fee_inr,
    discount_inr,
    status
FROM stg_orders;

CREATE OR REPLACE TABLE fact_ad_clicks AS
SELECT
    ROW_NUMBER() OVER () AS click_fact_key,
    *
FROM stg_ad_clicks;

CREATE OR REPLACE TABLE fact_ad_impressions AS
SELECT
    ROW_NUMBER() OVER () AS impression_fact_key,
    *
FROM stg_ad_impressions;

CREATE OR REPLACE TABLE fact_sessions AS
SELECT
    ROW_NUMBER() OVER () AS session_fact_key,
    *
FROM stg_sessions;
