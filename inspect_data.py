
import duckdb

con = duckdb.connect("tomato_ads.duckdb", read_only=True)

print("\n========== TOMATO ADS DATA VALIDATION ==========\n")

# 1. Order status distribution
print("1. ORDER STATUS COUNTS")
print(
    con.execute("""
        SELECT status, COUNT(*) AS total_orders
        FROM stg_orders
        GROUP BY status
        ORDER BY total_orders DESC
    """).fetchdf().to_string(index=False)
)

# 2. Sample orders
print("\n2. SAMPLE ORDERS")
print(con.execute("SELECT * FROM stg_orders LIMIT 5").fetchdf().to_string(index=False))

# 3. Duplicate primary keys
print("\n3. DUPLICATE ID CHECKS")

checks = {
    "orders": ("stg_orders", "order_id"),
    "ad_clicks": ("stg_ad_clicks", "click_id"),
    "campaigns": ("stg_campaigns", "campaign_id"),
    "restaurants": ("stg_restaurants", "restaurant_id")
}

for name, (table, column) in checks.items():
    result = con.execute(
        f'SELECT COUNT(*) - COUNT(DISTINCT "{column}") FROM {table}'
    ).fetchone()[0]
    print(f"{name}: {result} duplicate IDs")

# 4. Order date range
print("\n4. ORDER DATE RANGE")
print(con.execute("""
    SELECT MIN(order_ts) AS first_order,
           MAX(order_ts) AS last_order
    FROM stg_orders
""").fetchdf().to_string(index=False))

# 5. Null checks
print("\n5. IMPORTANT NULL CHECKS")
for table, columns in {
    "stg_orders": ["order_id", "restaurant_id", "order_ts", "status"],
    "stg_ad_clicks": ["click_id", "campaign_id", "click_ts"],
    "stg_campaigns": ["campaign_id", "restaurant_id"]
}.items():
    for column in columns:
        count = con.execute(
            f'SELECT COUNT(*) FROM {table} WHERE "{column}" IS NULL'
        ).fetchone()[0]
        print(f"{table}.{column}: {count} nulls")

print("\n========== VALIDATION FINISHED ==========")

con.close()
