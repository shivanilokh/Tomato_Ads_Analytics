
# Tomato Ads Analytics – Business Questions and Answers

**Analysis Period:** 6 April 2026 – 4 October 2026  
**Currency:** Indian Rupees (INR)  
**Timezone:** IST

## 1. Business Questions – Final Answers

| No. | Business Question | SQL Result |
|---|---|---|
| 1 | Total GMV over six months | ₹44,08,75,709 |
| 2 | Restaurants that ran Boost at least once | 411 |
| 3 | Overall Boost CTR | 2.2937% |
| 4 | Boost clicks that led to a delivered order | 6.3248% |
| 5 | Total ad spend | ₹77,74,394.02 |
| 6 | Calculated ROAS vs sales-reported ROAS | 3.79x vs 3.00x |
| 7 | City with highest CTR | Ahmedabad – 3.328% |
| 8 | Cuisine with highest click conversion | Pizza – 7.1733% |
| 9 | AOV before vs after launch at Boost restaurants | ₹584.62 vs ₹573.54; difference: -₹11.08 |
| 10 | Lowest GMV week in Kolkata | 24 August 2026; ₹15,02,415; fall of ₹3,95,857 from previous week |
| 11 | Cancelled and payment-failed order shares | 3.9474% cancelled; 1.5892% payment failed |
| 12 | Highest-spending restaurant | Che Street Food Kitchen 93 – ₹40,783.67 |
| 13 | Ad spend share from top 10% advertisers | 19.2562% |
| 14 | India GMV change: Week 21 vs Week 20 | Decreased by ₹1,14,862 (-0.6909%) |
| 15 | Distinct customers who clicked and then ordered from that restaurant | 39,927 |

## 2. Metric Definitions and Analytical Decisions

### GMV
- Calculated using `items_value_inr`.
- Only delivered order attempts are included.
- Delivery fees are excluded.
- Discounts are reported separately and are not silently deducted.

### Ad Spend
- Sum of `cost_inr` from Boost ad clicks.
- Currency is INR.

### Click-Through Rate (CTR)
- Formula: Total Boost clicks / Total served impressions.
- Uses `impressions`, not `viewable_impressions`.

### Conversion Rate
- Formula: Clicks with at least one attributed delivered order / Total Boost clicks.
- A click is counted as converted if it leads to at least one qualifying delivered order.

### ROAS
- Formula: Attributed delivered item revenue / Total ad spend.
- Attribution uses the documented seven-day click window.
- Calculated ROAS is compared with the sales team's reported 3x.

### Attribution Rule
- An order attempt is attributed to the most recent earlier Boost click.
- The click must be within seven days before the order.
- Customer and restaurant must match.
- Only delivered orders qualify.
- One order attempt can receive at most one attributed click.
- The seven-day window is an analytical assumption because the original specification did not define an attribution window.

### Order Handling
- The source contains repeated order IDs.
- Each source row represents an order attempt and receives a unique analytical key.
- Repeated order IDs are investigated and are not automatically deleted.
- Cancelled and payment-failed attempts are excluded from delivered GMV.

### Week Definition
- Calendar week is Monday to Sunday, using ISO week numbering.
- All timestamps are interpreted in IST.

## 3. Important Interpretation Notes

1. Calculated ROAS is approximately 3.79x, compared with the sales team's reported 3x. The difference requires further investigation.
2. The AOV comparison is descriptive and does not prove that Boost caused the change.
3. The seven-day attribution window is an explicit analytical choice and should be tested for sensitivity.
4. Repeated source order IDs must be investigated before treating order attempts as unique customer purchases.
5. Incremental ROAS will be estimated separately using Difference-in-Differences analysis. Attributed ROAS is not the same as incremental ROAS.

## 4. Data Quality Summary

- Duplicate analytical order-attempt keys: 0
- Duplicate analytical click keys: 0
- Unmatched order restaurants: 0
- Unmatched click restaurants: 0
- Unmatched click campaigns: 0
- Unmatched impression campaigns: 0
- Campaign-restaurant mismatches: 0
- Unmatched order-calendar dates: 0
- Unmatched session-calendar dates: 0
- Negative item values: 0
- Negative delivery fees: 0
- Negative discounts: 0
- Negative click costs: 0

**Conclusion:** All 15 business questions have SQL results. Metric assumptions and data quality checks are documented. Causal impact will be evaluated separately in the incrementality analysis.

## 5. Attribution Quality Check

The attribution analysis identified 51,164 delivered order attempts linked to 50,907 distinct ad clicks.

A total of 255 clicks were associated with more than one delivered order attempt. These clicks generated 257 additional order attributions, with a maximum of 3 order attempts linked to a single click.

The attribution rule allows one click to receive credit for multiple distinct delivered order attempts. Therefore, attributed revenue and ROAS may be higher than they would be under a stricter one-click-one-order attribution rule.

This limitation is documented and will be considered during incrementality and sensitivity analysis.

This check identifies a potential attribution inflation risk; it does not quantify the exact overstatement in ROAS.
