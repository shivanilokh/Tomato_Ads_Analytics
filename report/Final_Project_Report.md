# TOMATO ADS ANALYTICS

## Advertising Campaign Incrementality & Performance Analysis

**Project Type:** End-to-End Data Analytics  
**Analysis Period:** 6 April 2026 – 4 October 2026  
**Currency:** Indian Rupees (INR)  
**Timezone:** IST  
**Tools:** Python, SQL, DuckDB, Jupyter Notebook, Pandas, Matplotlib, Statsmodels

---

# 1. PROJECT OVERVIEW

Tomato Ads Analytics is an end-to-end data analytics project designed to evaluate the performance and incremental business impact of Boost advertising campaigns.

The project analyzes restaurant GMV, advertising spend, impressions, clicks, conversions, and campaign participation.

SQL and Python are used for data processing, analysis, validation, and visualization.

A Difference-in-Differences (DiD) approach is used to estimate the incremental impact of advertising campaigns by comparing treatment and control restaurants.

# 2. BUSINESS PROBLEM AND OBJECTIVES

## 2.1 Business Problem

The business wants to understand whether Boost advertising campaigns generate additional GMV or simply receive credit for orders that might have happened organically.

The analysis also investigates the reported 3x ROAS claim and the unusual GMV movement during Week 21.

## 2.2 Project Objectives

- Analyze overall business GMV.
- Evaluate advertising campaign performance.
- Calculate CTR, conversion rate, and ROAS.
- Identify high-performing cities and cuisines.
- Analyze restaurant advertising expenditure.
- Investigate cancellations and payment failures.
- Compare treatment and control restaurants.
- Estimate incremental advertising impact using DiD.
- Investigate weekly GMV changes.
- Provide actionable business recommendations.

# 3. DATASET OVERVIEW

The project uses seven datasets:

1. Orders
2. Ad Clicks
3. Ad Impressions
4. Campaigns
5. Restaurants
6. Sessions
7. Calendar

## 3.1 Dataset Statistics

| Dataset | Records |
|---|---:|
| Orders | 813,135 |
| Ad Clicks | 804,876 |
| Ad Impressions | 30,821 |
| Campaigns | 411 |
| Restaurants | 1,080 |
| Sessions | 4,920 |
| Calendar | 1,638 |

## 3.2 Analysis Period

**Start Date:** 6 April 2026

**End Date:** 4 October 2026

The project covers nine cities.

# 4. DATA CLEANING AND VALIDATION

Data validation was performed before the main analysis.

The following checks were conducted:

- Dataset row-count validation.
- Column and data-type verification.
- Missing-value checks.
- Duplicate order ID checks.
- Date-range validation.
- Order-status validation.
- Primary-key checks.
- Data consistency checks.

## 4.1 Order Status Distribution

| Order Status | Records |
|---|---:|
| Delivered | 768,115 |
| Cancelled | 32,098 |
| Payment Failed | 12,922 |
| **Total** | **813,135** |

## 4.2 Data Quality Findings

- 1,200 repeated order IDs were identified.
- No null values were found in the checked key fields.
- The order date range was verified.
- Repeated order IDs were flagged for investigation rather than automatically deleted.

# 5. DATABASE DESIGN AND SQL ANALYSIS

DuckDB was used for analytical database operations.

The project follows a structured analytical data model.

## 5.1 Database Tables

### Fact Tables

- `fact_orders`
- `fact_ad_clicks`
- `fact_ad_impressions`

### Dimension Tables

- `dim_restaurants`
- `dim_campaigns`
- `dim_calendar`

## 5.2 SQL Analysis

SQL was used for:

- Total GMV calculation.
- Campaign performance analysis.
- Restaurant-level analysis.
- City-wise performance.
- Weekly GMV trends.
- Advertising spend analysis.
- Order-status analysis.
- Click-to-order attribution.
- Treatment and control identification.

# 6. METRIC DEFINITIONS AND ASSUMPTIONS

| Metric | Definition |
|---|---|
| GMV | Sum of delivered order item value |
| Ad Spend | Total Boost click cost |
| CTR | Total Boost clicks / Total served impressions |
| Conversion Rate | Clicks with at least one attributed delivered order / Total Boost clicks |
| ROAS | Attributed delivered revenue / Ad Spend |
| Incremental ROAS | Estimated incremental revenue / Ad Spend |

## 6.1 Analytical Assumptions

- Timezone: IST.
- Week: Monday to Sunday.
- Qualifying order status: Delivered.
- Revenue field: `items_value_inr`.
- Delivery fees are excluded.
- Discounts are reported separately.
- Attribution window: 7 days.
- Attribution uses the most recent earlier Boost click for the same customer and restaurant.
- An order attempt receives at most one attributed click.
- Campaigns are active from `start_date` through `end_date`, inclusive.

# 7. PYTHON DATA ANALYSIS

Python was used for data analysis and visualization.

## 7.1 Libraries Used

- Pandas
- NumPy
- Matplotlib
- Statsmodels
- DuckDB

## 7.2 Analytical Activities

- Data loading and inspection.
- Data preparation.
- Weekly GMV aggregation.
- Treatment and control comparison.
- Campaign activity analysis.
- City-wise GMV analysis.
- Pre-campaign and post-campaign comparison.
- Statistical testing.
- Business insights generation.

# 8. INCREMENTALITY AND DIFFERENCE-IN-DIFFERENCES ANALYSIS

The project uses Difference-in-Differences (DiD) to estimate the incremental effect of Boost advertising.

## 8.1 Treatment and Control Groups

| Group | Restaurants |
|---|---:|
| Total Restaurants | 1,080 |
| Treatment Restaurants | 411 |
| Potential Control Restaurants | 669 |

## 8.2 Campaign Rollout

Boost was launched on 1 June 2026 in Bengaluru, Hyderabad, Pune, and Chennai.

It was launched on 27 July 2026 in five additional cities.

Restaurants self-selected into campaigns.

## 8.3 Statistical Analysis

A pre-campaign trend test was performed using an interaction term.

**Results:**

- Interaction coefficient: 62.0694
- P-value: 0.1007
- 95% Confidence Interval: [-12.0404, 136.1792]

The p-value is above the 0.05 significance threshold. The test does not provide statistically significant evidence of a differential pre-trend at the 5% level.

However, this does not prove that the parallel-trends assumption holds.

The DiD results should be interpreted with caution because campaign participation was self-selected.

# 9. DATA VISUALIZATION

Five visualizations were generated using Matplotlib.

## 9.1 Weekly GMV Trend

![Weekly GMV Trend](step_7_1_weekly_gmv_trend.png)

## 9.2 Weekly Active Campaign Restaurants

![Active Campaigns](step_7_2_active_campaigns.png)

## 9.3 Active vs Inactive GMV

![Active vs Inactive GMV](step_7_3_active_vs_inactive_gmv.png)

## 9.4 City-wise GMV

![City-wise GMV](step_7_4_city_wise_gmv.png)

## 9.5 Pre and Post Campaign Comparison

![Pre Post Comparison](step_7_5_pre_post_comparison.png)

# 10. KEY BUSINESS FINDINGS

The analysis answers 15 business questions using SQL queries across the six-month analysis period from 6 April 2026 to 4 October 2026.

## 10.1 Business Questions and Final Answers

| No. | Business Question | Final SQL Result |
|---|---|---|
| 1 | Total GMV over six months | ₹44,08,75,709 |
| 2 | Restaurants that ran Boost at least once | 411 |
| 3 | Overall Boost CTR | 2.2937% |
| 4 | Boost clicks that led to a delivered order | 6.3248% |
| 5 | Total advertising spend | ₹77,74,394.02 |
| 6 | Calculated ROAS vs sales-reported ROAS | 3.79x vs 3.00x |
| 7 | City with highest CTR | Ahmedabad – 3.328% |
| 8 | Cuisine with highest click conversion | Pizza – 7.1733% |
| 9 | AOV before vs after Boost launch | ₹584.62 vs ₹573.54 |
| 10 | Lowest GMV week in Kolkata | 24 August 2026 – ₹15,02,415 |
| 11 | Cancelled and payment-failed order shares | 3.9474% and 1.5892% |
| 12 | Highest-spending restaurant | Che Street Food Kitchen 93 – ₹40,783.67 |
| 13 | Ad spend share from top 10% advertisers | 19.2562% |
| 14 | India GMV change: Week 21 vs Week 20 | Decreased by ₹1,14,862 (-0.6909%) |
| 15 | Distinct customers who clicked and then ordered from the same restaurant | 39,927 |

## 10.2 Important Business Insights

**1. Overall Business Performance**

Total GMV during the analysis period was ₹44,08,75,709, indicating the overall transaction value generated through delivered orders.

**2. Boost Campaign Adoption**

A total of 411 restaurants ran Boost campaigns at least once during the analysis period.

**3. Advertising Engagement**

Overall Boost CTR was 2.2937%, while the click-to-delivered-order conversion rate was 6.3248%.

**4. Advertising Return**

Calculated ROAS was 3.79x compared with the sales team's reported 3.00x. This difference requires further investigation.

**5. Geographic Performance**

Ahmedabad recorded the highest CTR at 3.328%.

**6. Cuisine Performance**

Pizza recorded the highest click conversion rate at 7.1733%.

**7. Average Order Value**

AOV decreased from ₹584.62 before Boost launch to ₹573.54 after launch, a descriptive difference of ₹11.08.

This comparison does not establish that Boost caused the decrease.

**8. Kolkata Weekly Performance**

The lowest GMV week in Kolkata was 24 August 2026, with GMV of ₹15,02,415. This was ₹3,95,857 lower than the previous week.

**9. Order Quality**

Cancelled orders represented 3.9474%, while payment-failed orders represented 1.5892%.

**10. Advertising Spend Concentration**

The top 10% of advertisers accounted for 19.2562% of total advertising spend.

**11. Weekly India GMV Movement**

India GMV decreased by ₹1,14,862 (-0.6909%) in Week 21 compared with Week 20.

## 10.3 Metric Definitions and Analytical Decisions

| Metric | Definition |
|---|---|
| GMV | Sum of delivered order item value |
| Ad Spend | Sum of Boost click cost in INR |
| CTR | Total Boost clicks / Total served impressions |
| Conversion Rate | Clicks with at least one attributed delivered order / Total Boost clicks |
| ROAS | Attributed delivered item revenue / Total ad spend |

### Attribution Rules

- A seven-day click attribution window is used.
- The most recent earlier Boost click is selected.
- Customer and restaurant must match.
- Only delivered orders qualify.
- One order attempt can receive at most one attributed click.
- A single click can receive credit for multiple distinct delivered order attempts.

### Order Handling

- Each source row represents an order attempt.
- Repeated source order IDs are investigated rather than automatically deleted.
- Each source row receives a unique analytical key.
- Cancelled and payment-failed attempts are excluded from delivered GMV.

### Week Definition

- Calendar weeks run Monday to Sunday.
- ISO week numbering is used.
- All timestamps are interpreted in IST.

### Additional Analytical Decisions

- Delivery fees are excluded from GMV.
- Discounts are reported separately and are not silently deducted.
- CTR uses served impressions, not viewable impressions.
- The seven-day attribution window is an analytical assumption because the original specification did not define one.

## 10.4 Attribution Quality Check

The attribution analysis identified 51,164 delivered order attempts linked to 50,907 distinct ad clicks.

A total of 255 clicks were associated with more than one delivered order attempt.

These clicks generated 257 additional order attributions, with a maximum of three order attempts linked to a single click.

The attribution rule allows one click to receive credit for multiple distinct delivered order attempts. Therefore, attributed revenue and ROAS may be higher than under a stricter one-click-one-order attribution rule.

This represents a potential attribution inflation risk. However, the exact amount of ROAS overstatement has not been quantified.

## 10.5 Data Quality Summary

| Validation Check | Result |
|---|---:|
| Duplicate analytical order-attempt keys | 0 |
| Duplicate analytical click keys | 0 |
| Unmatched order restaurants | 0 |
| Unmatched click restaurants | 0 |
| Unmatched click campaigns | 0 |
| Unmatched impression campaigns | 0 |
| Campaign-restaurant mismatches | 0 |
| Unmatched order-calendar dates | 0 |
| Unmatched session-calendar dates | 0 |
| Negative item values | 0 |
| Negative delivery fees | 0 |
| Negative discounts | 0 |
| Negative click costs | 0 |

## 10.6 Interpretation and Limitations

1. Calculated ROAS of 3.79x differs from the sales-reported 3x and requires further investigation.
2. The AOV comparison is descriptive and does not establish causation.
3. The seven-day attribution window should be tested through sensitivity analysis.
4. Repeated source order IDs require investigation before interpreting order attempts as unique customer purchases.
5. Attributed ROAS is not equivalent to incremental ROAS.
6. Incremental advertising impact is evaluated separately using Difference-in-Differences analysis.

**Conclusion:** All 15 business questions have SQL results. Metric definitions, attribution assumptions, and data quality checks are documented. Causal advertising impact is evaluated separately in the incrementality analysis.

# 11. BUSINESS RECOMMENDATIONS

Based on the analytical findings, the following areas should guide business decisions:

1. **Measure Incremental Revenue:** Evaluate advertising using incremental revenue, not only attributed revenue.
2. **Monitor Advertising Funnel Metrics:** Monitor CTR and conversion rate separately to identify where campaign performance can improve.
3. **Optimize Geographic and Cuisine Performance:** Identify cities and cuisines with strong advertising performance and investigate opportunities for campaign optimization.
4. **Monitor Restaurant-Level Advertising Expenditure:** Review restaurant-level spend and campaign outcomes to understand spending concentration.
5. **Investigate Weekly GMV Movements:** Examine unusual weekly GMV changes, including the observed Week 21 decline.
6. **Improve Data Quality:** Maintain order-attempt-level identifiers and investigate repeated source order IDs.
7. **Monitor Order Quality:** Track cancellation and payment failure rates to identify potential operational issues.
8. **Strengthen Causal Measurement:** Use controlled experiments where possible to improve the reliability of incremental impact estimates.
9. **Segment Campaign Performance:** Evaluate campaign outcomes across different restaurant segments to support more informed decisions.

# 12. CFO MEMO

**To:** Chief Financial Officer  
**Subject:** Tomato Ads – Advertising Performance and Incrementality Review  
**Analysis Period:** 6 April 2026 – 4 October 2026  
**Currency:** Indian Rupees (INR)

## Executive Summary

The Tomato Ads Analytics review evaluates restaurant GMV, Boost advertising expenditure, campaign engagement, attributed conversions, and potential incremental business impact.

The analysis recorded total GMV of ₹44,08,75,709 and Boost advertising expenditure of ₹77,74,394.02. Calculated attributed ROAS was 3.79x, compared with the sales-reported ROAS of 3.00x. This difference requires reconciliation of revenue attribution rules, reporting definitions, and campaign-level calculations.

## Key Financial Findings

- **Total GMV:** ₹44,08,75,709
- **Boost Ad Spend:** ₹77,74,394.02
- **Calculated Attributed ROAS:** 3.79x
- **Sales-Reported ROAS:** 3.00x
- **Boost CTR:** 2.2937%
- **Click Conversion Rate:** 6.3248%
- **Restaurants Participating in Boost:** 411

## Key Risks and Considerations

1. Attributed ROAS should not be interpreted as incremental ROAS. It may include orders that could have occurred without advertising.
2. The Difference-in-Differences pre-trend test produced a p-value of 0.1007. This does not provide statistically significant evidence of differential pre-trends at the 5% level, but it does not prove the parallel-trends assumption.
3. Campaign participation was self-selected, which limits causal interpretation.
4. The seven-day click attribution window is an analytical assumption and should be tested through sensitivity analysis.
5. Multiple delivered order attempts associated with the same click create a potential attribution inflation risk. The exact ROAS overstatement has not been quantified.

## Recommendations for Financial Decision-Making

1. Reconcile calculated ROAS with the sales-reported 3.00x figure before using either as the sole basis for budget decisions.
2. Evaluate advertising using incremental GMV and incremental ROAS, not attributed revenue alone.
3. Run controlled campaign experiments to improve causal measurement.
4. Monitor advertising spend, CTR, conversion, and restaurant-level performance regularly.
5. Perform attribution-window sensitivity analysis and strengthen order-level data validation.

## CFO Conclusion

The analysis provides a useful financial and operational view of Tomato Ads performance. However, the current attributed ROAS and observational incrementality analysis are not sufficient on their own to establish the causal return on advertising investment.

Further reconciliation, controlled experimentation, and attribution validation are recommended before making major advertising budget allocation decisions.

# 13. CONCLUSION

Tomato Ads Analytics demonstrates an end-to-end analytical workflow combining SQL, Python, data validation, business metrics, statistical testing, and visualization.

The project provides a structured approach to evaluating advertising campaign performance and investigating the incremental business impact of Boost campaigns.

The Difference-in-Differences framework provides a foundation for comparing treatment and control groups, while the pre-trend assessment highlights the importance of validating assumptions before drawing causal conclusions.

The analysis can support more informed advertising investment decisions, campaign optimization, and data-driven business planning.

---

**Project:** Tomato Ads Analytics  
**Analysis Period:** April 2026 – October 2026  
**Documentation:** Final Project Report