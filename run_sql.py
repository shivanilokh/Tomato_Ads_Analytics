
import duckdb
from pathlib import Path

con = duckdb.connect("tomato_ads.duckdb")

files = [
    Path("sql/models/01_star_schema.sql"),
    Path("sql/models/02_data_quality_tests.sql"),
    Path("sql/models/03_business_questions.sql")
]

for file in files:
    print("\n===================================")
    print("RUNNING:", file)
    print("===================================")

    if not file.exists():
        print("ERROR: File not found:", file)
        continue

    sql_text = file.read_text(encoding="utf-8")

    statements = [
        statement.strip()
        for statement in sql_text.split(";")
        if statement.strip()
    ]

    for number, statement in enumerate(statements, start=1):
        try:
            result = con.execute(statement)

            if result is not None and result.description:
                print(f"\nResult {number}:")
                print(result.fetchdf().to_string(index=False))

        except Exception as error:
            print(f"\nERROR in statement {number}:")
            print(error)

con.close()

print("\n===================================")
print("SQL EXECUTION FINISHED")
print("===================================")

