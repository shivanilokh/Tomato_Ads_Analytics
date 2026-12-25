
import duckdb

con = duckdb.connect("tomato_ads.duckdb", read_only=True)

# Find clicks linked to more than one order
query = """
SELECT
    click_id,
    COUNT(DISTINCT order_attempt_key) AS attributed_orders
FROM fact_attributed_orders
GROUP BY click_id
HAVING COUNT(DISTINCT order_attempt_key) > 1
ORDER BY attributed_orders DESC;
"""

result = con.execute(query).fetchdf()

print("\n===== MULTIPLE ORDER ATTRIBUTION =====")

if result.empty:
    print("No click is attributed to multiple orders.")
else:
    print("Clicks attributed to multiple orders:", len(result))
    print(result.head(10).to_string(index=False))

# Correct summary
summary = con.execute("""
WITH click_summary AS (
    SELECT
        click_id,
        COUNT(DISTINCT order_attempt_key) AS order_count
    FROM fact_attributed_orders
    GROUP BY click_id
)
SELECT
    (SELECT COUNT(DISTINCT click_id)
     FROM fact_attributed_orders) AS total_attributed_clicks,

    (SELECT COUNT(DISTINCT order_attempt_key)
     FROM fact_attributed_orders) AS attributed_order_attempts,

    COUNT(*) FILTER (WHERE order_count > 1)
        AS clicks_with_multiple_orders,

    SUM(order_count - 1) AS extra_order_attributions,

    MAX(order_count) AS max_orders_per_click
FROM click_summary;
""").fetchdf()

print("\n===== FINAL SUMMARY =====")
print(summary.to_string(index=False))

con.close()
