
-- TOMATO ADS ANALYTICS
-- M2: 15 Business Questions

-- Attribution rule:
-- Same customer and restaurant, latest earlier click,
-- within 7 days before a delivered order.

CREATE OR REPLACE TABLE fact_attributed_orders AS
WITH click_candidates AS (
    SELECT
        o.order_attempt_key,
        o.order_id,
        o.restaurant_id,
        o.customer_id,
        o.city,
        o.order_ts,
        o.items_value_inr,
        c.click_id,
        c.click_ts,
        ROW_NUMBER() OVER (
            PARTITION BY o.order_attempt_key
            ORDER BY c.click_ts DESC
        ) AS click_rank
    FROM fact_orders o
    JOIN fact_ad_clicks c
        ON o.customer_id = c.customer_id
       AND o.restaurant_id = c.restaurant_id
       AND c.click_ts <= o.order_ts
       AND c.click_ts >= o.order_ts - INTERVAL '7 days'
    WHERE o.status = 'delivered'
)
SELECT *
FROM click_candidates
WHERE click_rank = 1;


-- Q1. Total GMV
SELECT SUM(items_value_inr) AS total_gmv_inr
FROM fact_orders
WHERE status = 'delivered';


-- Q2. Restaurants that ran Boost
SELECT COUNT(DISTINCT restaurant_id) AS restaurants_ran_boost
FROM dim_campaigns;


-- Q3. Overall CTR
WITH click_total AS (
    SELECT COUNT(*) AS clicks FROM fact_ad_clicks
),
impression_total AS (
    SELECT SUM(impressions) AS impressions
    FROM fact_ad_impressions
)
SELECT
    clicks,
    impressions,
    clicks * 1.0 / NULLIF(impressions, 0) AS overall_ctr
FROM click_total CROSS JOIN impression_total;


-- Q4. Clicks that led to delivered orders
SELECT
    COUNT(DISTINCT click_id) * 1.0 /
    (SELECT COUNT(*) FROM fact_ad_clicks) AS click_to_order_rate,
    COUNT(DISTINCT click_id) AS converted_clicks
FROM fact_attributed_orders;


-- Q5. Total ad spend
SELECT SUM(cost_inr) AS total_ad_spend_inr
FROM fact_ad_clicks;


-- Q6. Calculated ROAS compared with reported 3x
WITH revenue AS (
    SELECT SUM(items_value_inr) AS attributed_revenue
    FROM fact_attributed_orders
),
spend AS (
    SELECT SUM(cost_inr) AS total_spend
    FROM fact_ad_clicks
)
SELECT
    attributed_revenue,
    total_spend,
    attributed_revenue / NULLIF(total_spend, 0) AS calculated_roas,
    3.0 AS sales_reported_roas
FROM revenue CROSS JOIN spend;


-- Q7. City with highest CTR
WITH clicks_by_city AS (
    SELECT r.city, COUNT(*) AS clicks
    FROM fact_ad_clicks c
    JOIN dim_restaurants r
        ON c.restaurant_id = r.restaurant_id
    GROUP BY r.city
),
impressions_by_city AS (
    SELECT r.city, SUM(i.impressions) AS impressions
    FROM fact_ad_impressions i
    JOIN dim_campaigns c
        ON i.campaign_id = c.campaign_id
    JOIN dim_restaurants r
        ON c.restaurant_id = r.restaurant_id
    GROUP BY r.city
)
SELECT
    c.city,
    c.clicks,
    i.impressions,
    c.clicks * 1.0 / NULLIF(i.impressions, 0) AS ctr
FROM clicks_by_city c
JOIN impressions_by_city i ON c.city = i.city
ORDER BY ctr DESC
LIMIT 1;


-- Q8. Cuisine with highest click-to-order conversion
WITH cuisine_clicks AS (
    SELECT r.cuisine, COUNT(DISTINCT c.click_id) AS total_clicks
    FROM fact_ad_clicks c
    JOIN dim_restaurants r
        ON c.restaurant_id = r.restaurant_id
    GROUP BY r.cuisine
),
cuisine_conversions AS (
    SELECT r.cuisine, COUNT(DISTINCT a.click_id) AS converted_clicks
    FROM fact_attributed_orders a
    JOIN dim_restaurants r
        ON a.restaurant_id = r.restaurant_id
    GROUP BY r.cuisine
)
SELECT
    c.cuisine,
    c.total_clicks,
    COALESCE(v.converted_clicks, 0) AS converted_clicks,
    COALESCE(v.converted_clicks, 0) * 1.0 /
        NULLIF(c.total_clicks, 0) AS conversion_rate
FROM cuisine_clicks c
LEFT JOIN cuisine_conversions v ON c.cuisine = v.cuisine
ORDER BY conversion_rate DESC
LIMIT 1;


-- Q9. AOV before and after city Boost launch
WITH boosted_restaurants AS (
    SELECT DISTINCT restaurant_id
    FROM dim_campaigns
),
orders_with_period AS (
    SELECT
        o.items_value_inr,
        CASE
            WHEN o.city IN (
                'Bengaluru', 'Hyderabad', 'Pune', 'Chennai'
            ) THEN DATE '2026-06-01'
            ELSE DATE '2026-07-27'
        END AS launch_date,
        o.order_ts::DATE AS order_date
    FROM fact_orders o
    JOIN boosted_restaurants b
        ON o.restaurant_id = b.restaurant_id
    WHERE o.status = 'delivered'
)
SELECT
    AVG(CASE
        WHEN order_date < launch_date THEN items_value_inr
    END) AS aov_before_launch_inr,
    AVG(CASE
        WHEN order_date >= launch_date THEN items_value_inr
    END) AS aov_after_launch_inr,
    AVG(CASE
        WHEN order_date >= launch_date THEN items_value_inr
    END)
    -
    AVG(CASE
        WHEN order_date < launch_date THEN items_value_inr
    END) AS aov_difference_inr
FROM orders_with_period;


-- Q10. Lowest GMV week in Kolkata
WITH weeks AS (
    SELECT DISTINCT DATE_TRUNC('week', date)::DATE AS week_start
    FROM dim_calendar
    WHERE city = 'Kolkata'
),
weekly_gmv AS (
    SELECT
        w.week_start,
        COALESCE(SUM(
            CASE WHEN o.status = 'delivered'
                 THEN o.items_value_inr ELSE 0 END
        ), 0) AS gmv
    FROM weeks w
    LEFT JOIN fact_orders o
        ON o.city = 'Kolkata'
       AND DATE_TRUNC('week', o.order_ts)::DATE = w.week_start
    GROUP BY w.week_start
),
with_previous AS (
    SELECT
        week_start,
        gmv,
        LAG(gmv) OVER (ORDER BY week_start) AS previous_week_gmv
    FROM weekly_gmv
)
SELECT
    week_start,
    gmv AS lowest_week_gmv_inr,
    previous_week_gmv,
    previous_week_gmv - gmv AS fall_from_previous_week_inr
FROM with_previous
ORDER BY gmv ASC
LIMIT 1;


-- Q11. Cancelled and payment-failed order shares
SELECT
    COUNT(*) AS total_order_attempts,
    COUNT(*) FILTER (WHERE status = 'cancelled') * 1.0 /
        COUNT(*) AS cancelled_share,
    COUNT(*) FILTER (WHERE status = 'payment_failed') * 1.0 /
        COUNT(*) AS payment_failed_share
FROM fact_orders;


-- Q12. Restaurant with highest Boost spend
SELECT
    r.restaurant_id,
    r.name AS restaurant_name,
    SUM(c.cost_inr) AS total_spend_inr
FROM fact_ad_clicks c
JOIN dim_restaurants r ON c.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id, r.name
ORDER BY total_spend_inr DESC
LIMIT 1;


-- Q13. Top 10 percent advertisers share of spend
WITH advertiser_spend AS (
    SELECT restaurant_id, SUM(cost_inr) AS spend
    FROM fact_ad_clicks
    GROUP BY restaurant_id
),
ranked AS (
    SELECT
        restaurant_id,
        spend,
        ROW_NUMBER() OVER (ORDER BY spend DESC) AS spend_rank,
        COUNT(*) OVER () AS advertiser_count
    FROM advertiser_spend
),
summary AS (
    SELECT
        SUM(spend) AS all_ad_spend,
        SUM(
            CASE
                WHEN spend_rank <= CEIL(advertiser_count * 0.10)
                THEN spend ELSE 0
            END
        ) AS top_10_percent_spend
    FROM ranked
)
SELECT
    top_10_percent_spend,
    all_ad_spend,
    top_10_percent_spend / NULLIF(all_ad_spend, 0)
        AS top_10_percent_spend_share
FROM summary;


-- Q14. Week 21 GMV compared with week 20
SELECT
    SUM(CASE
        WHEN order_ts::DATE BETWEEN DATE '2026-05-11'
        AND DATE '2026-05-17' THEN items_value_inr
        ELSE 0
    END) AS week_20_gmv,
    SUM(CASE
        WHEN order_ts::DATE BETWEEN DATE '2026-05-18'
        AND DATE '2026-05-24' THEN items_value_inr
        ELSE 0
    END) AS week_21_gmv,
    SUM(CASE
        WHEN order_ts::DATE BETWEEN DATE '2026-05-18'
        AND DATE '2026-05-24' THEN items_value_inr
        ELSE 0
    END)
    -
    SUM(CASE
        WHEN order_ts::DATE BETWEEN DATE '2026-05-11'
        AND DATE '2026-05-17' THEN items_value_inr
        ELSE 0
    END) AS change_in_gmv_inr
FROM fact_orders
WHERE status = 'delivered';


-- Q15. Distinct customers who clicked and then ordered
SELECT
    COUNT(DISTINCT customer_id)
        AS distinct_customers_clicked_then_ordered
FROM fact_attributed_orders;

