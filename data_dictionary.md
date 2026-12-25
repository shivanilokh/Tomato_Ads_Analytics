
# Tomato Ads Analytics – Data Dictionary

## Dataset Overview

- Period: 6 April 2026 to 4 October 2026
- Time zone: IST
- Coverage: 9 Indian cities
- Source: Tomato Ads production dataset

## 1. Orders (stg_orders / fact_orders)

Grain: One row per order attempt.

| Column | Meaning |
|---|---|
| order_attempt_key | Unique analytical key for each attempt |
| order_id | Source order identifier |
| restaurant_id | Restaurant identifier |
| customer_id | Customer identifier |
| city | Order city |
| order_ts | Order timestamp |
| platform | Ordering platform |
| app_version | App version |
| payment_method | Payment method |
| items_value_inr | Value of ordered items in INR |
| delivery_fee_inr | Delivery fee in INR |
| discount_inr | Discount in INR |
| status | delivered, cancelled, or payment_failed |

Repeated order IDs must be investigated. Do not delete them automatically.

## 2. Ad Clicks (stg_ad_clicks / fact_ad_clicks)

Grain: One row per Boost click.

| Column | Meaning |
|---|---|
| click_fact_key | Unique analytical row key |
| click_id | Source click identifier |
| restaurant_id | Restaurant receiving the click |
| customer_id | Customer who clicked |
| click_ts | Click timestamp |
| campaign_id | Boost campaign identifier |
| cost_inr | Amount paid by restaurant for the click |
| platform | Platform used for the click |

## 3. Ad Impressions (stg_ad_impressions / fact_ad_impressions)

Grain: One campaign per day.

| Column | Meaning |
|---|---|
| impression_fact_key | Unique analytical row key |
| campaign_id | Boost campaign identifier |
| date | Impression date |
| impressions | Total served impressions |
| viewable_impressions | Viewable impressions |

## 4. Campaigns (stg_campaigns / dim_campaigns)

Grain: One row per Boost campaign.

| Column | Meaning |
|---|---|
| campaign_id | Unique campaign identifier |
| restaurant_id | Restaurant running the campaign |
| start_date | Campaign start date |
| end_date | Campaign end date |
| cpc_bid_inr | Cost-per-click bid in INR |
| daily_budget_inr | Daily budget in INR |
| objective | Campaign objective |

## 5. Restaurants (stg_restaurants / dim_restaurants)

Grain: One row per restaurant.

| Column | Meaning |
|---|---|
| restaurant_id | Unique restaurant identifier |
| name | Restaurant name |
| city | Restaurant city |
| cuisine | Restaurant cuisine |
| rating | Restaurant rating |
| avg_item_price | Average item price |
| onboarded_at | Date restaurant joined the platform |

## 6. Sessions (stg_sessions / fact_sessions)

Grain: City, date, platform, and app version.

| Column | Meaning |
|---|---|
| city | City |
| date | Session date |
| platform | Platform |
| app_version | App version |
| sessions | Number of app sessions |

## 7. Calendar (stg_calendar / dim_calendar)

Grain: One city per date.

| Column | Meaning |
|---|---|
| date | Calendar date |
| city | City |
| rain_mm | Rainfall in millimetres |
| is_festival | Whether a festival occurred |
| festival_name | Festival name |

## Data Quality Notes

- Source order IDs contain repeated values. These require investigation.
- The analytical order_attempt_key identifies individual order-attempt rows.
- Cancelled and payment_failed attempts are not completed sales.
- No source rows should be deleted without documented justification.
