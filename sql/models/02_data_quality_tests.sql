
-- TOMATO ADS ANALYTICS
-- DATA QUALITY TESTS

-- 1. Unique analytical keys
SELECT 'duplicate_order_attempt_key' AS test_name, COUNT(*) AS issue_count
FROM (
    SELECT order_attempt_key
    FROM fact_orders
    GROUP BY order_attempt_key
    HAVING COUNT(*) > 1
);

SELECT 'duplicate_click_fact_key' AS test_name, COUNT(*) AS issue_count
FROM (
    SELECT click_fact_key
    FROM fact_ad_clicks
    GROUP BY click_fact_key
    HAVING COUNT(*) > 1
);

-- 2. Repeated source order IDs (investigate, do not delete)
SELECT order_id, COUNT(*) AS attempt_count
FROM fact_orders
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY attempt_count DESC
LIMIT 20;

-- 3. Dimension key duplicates
SELECT restaurant_id, COUNT(*) AS row_count
FROM dim_restaurants
GROUP BY restaurant_id
HAVING COUNT(*) > 1;

SELECT campaign_id, COUNT(*) AS row_count
FROM dim_campaigns
GROUP BY campaign_id
HAVING COUNT(*) > 1;

-- 4. Important null checks
SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS null_order_ids,
    COUNT(*) FILTER (WHERE restaurant_id IS NULL) AS null_order_restaurant_ids,
    COUNT(*) FILTER (WHERE order_ts IS NULL) AS null_order_timestamps,
    COUNT(*) FILTER (WHERE status IS NULL) AS null_order_statuses
FROM fact_orders;

SELECT
    COUNT(*) FILTER (WHERE click_id IS NULL) AS null_click_ids,
    COUNT(*) FILTER (WHERE campaign_id IS NULL) AS null_click_campaign_ids,
    COUNT(*) FILTER (WHERE click_ts IS NULL) AS null_click_timestamps
FROM fact_ad_clicks;

-- 5. Relationship checks
SELECT COUNT(*) AS unmatched_order_restaurants
FROM fact_orders o
LEFT JOIN dim_restaurants r
    ON o.restaurant_id = r.restaurant_id
WHERE r.restaurant_id IS NULL;

SELECT COUNT(*) AS unmatched_click_restaurants
FROM fact_ad_clicks c
LEFT JOIN dim_restaurants r
    ON c.restaurant_id = r.restaurant_id
WHERE r.restaurant_id IS NULL;

SELECT COUNT(*) AS unmatched_click_campaigns
FROM fact_ad_clicks c
LEFT JOIN dim_campaigns p
    ON c.campaign_id = p.campaign_id
WHERE p.campaign_id IS NULL;

SELECT COUNT(*) AS unmatched_impression_campaigns
FROM fact_ad_impressions i
LEFT JOIN dim_campaigns p
    ON i.campaign_id = p.campaign_id
WHERE p.campaign_id IS NULL;

-- 6. Campaign and restaurant consistency
SELECT COUNT(*) AS campaign_restaurant_mismatches
FROM fact_ad_clicks c
JOIN dim_campaigns p
    ON c.campaign_id = p.campaign_id
WHERE c.restaurant_id <> p.restaurant_id;

-- 7. Calendar relationships
SELECT COUNT(*) AS unmatched_order_calendar_dates
FROM fact_orders o
LEFT JOIN dim_calendar d
    ON CAST(o.order_ts AS DATE) = d.date
   AND o.city = d.city
WHERE d.date IS NULL;

SELECT COUNT(*) AS unmatched_session_calendar_dates
FROM fact_sessions s
LEFT JOIN dim_calendar d
    ON s.date = d.date
   AND s.city = d.city
WHERE d.date IS NULL;

-- 8. Invalid numeric values
SELECT
    COUNT(*) FILTER (WHERE items_value_inr < 0) AS negative_item_values,
    COUNT(*) FILTER (WHERE delivery_fee_inr < 0) AS negative_delivery_fees,
    COUNT(*) FILTER (WHERE discount_inr < 0) AS negative_discounts
FROM fact_orders;

SELECT
    COUNT(*) FILTER (WHERE cost_inr < 0) AS negative_click_costs
FROM fact_ad_clicks;


-- INVESTIGATE UNMATCHED ORDER CALENDAR DATES

SELECT
    o.city,
    CAST(o.order_ts AS DATE) AS order_date,
    COUNT(*) AS unmatched_order_rows
FROM fact_orders o
LEFT JOIN dim_calendar d
    ON CAST(o.order_ts AS DATE) = d.date
   AND o.city = d.city
WHERE d.date IS NULL
GROUP BY
    o.city,
    CAST(o.order_ts AS DATE)
ORDER BY unmatched_order_rows DESC
LIMIT 30;


-- CHECK CITY NAMES IN CALENDAR TABLE

SELECT DISTINCT city
FROM dim_calendar
ORDER BY city;

-- CHECK CITY NAMES IN ORDER TABLE

SELECT DISTINCT city
FROM fact_orders
ORDER BY city;
