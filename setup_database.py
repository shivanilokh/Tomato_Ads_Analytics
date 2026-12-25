
from pathlib import Path
import duckdb

# Project folder
ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data" / "raw"

# Check dataset files
required_files = [
    "orders.csv",
    "ad_clicks.csv",
    "ad_impressions.csv",
    "campaigns.csv",
    "restaurants.csv",
    "sessions.csv",
    "calendar.csv"
]

for file in required_files:
    if not (DATA / file).exists():
        raise FileNotFoundError(f"Missing file: {file}")

# Create DuckDB database
db_path = ROOT / "tomato_ads.duckdb"
con = duckdb.connect(str(db_path))

# Create staging views
for name in [
    "orders",
    "ad_clicks",
    "ad_impressions",
    "campaigns",
    "restaurants",
    "sessions",
    "calendar"
]:
    csv_path = str(DATA / f"{name}.csv").replace("\\", "/")
    con.execute(
        f"""
        CREATE OR REPLACE VIEW stg_{name} AS
        SELECT * FROM read_csv_auto('{csv_path}', header=true)
        """
    )

# Check row counts
print("\nTOMATO ADS DATA CHECK")
print("-" * 40)

for name in required_files:
    table = name.replace(".csv", "")
    count = con.execute(
        f"SELECT COUNT(*) FROM stg_{table}"
    ).fetchone()[0]

    print(f"{table}: {count:,} rows")

print("\nDatabase created successfully!")
print(f"Database location: {db_path}")

con.close()
