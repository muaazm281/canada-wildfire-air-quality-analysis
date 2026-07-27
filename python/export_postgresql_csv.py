"""Export verified SQLite raw tables as PostgreSQL-ready CSV files."""

import csv
import sqlite3
from pathlib import Path


PROJECT_ROOT = Path(__file__).resolve().parents[1]
DATABASE = PROJECT_ROOT / "data" / "processed" / "canada_air_quality.db"
OUTPUT_DIR = PROJECT_ROOT / "data" / "processed" / "postgresql_import"
TABLES = ("raw_naps_hourly", "raw_stations", "raw_wildfires")


def export_table(connection: sqlite3.Connection, table: str) -> int:
    cursor = connection.execute(f"SELECT * FROM {table}")
    columns = [description[0] for description in cursor.description]
    output_path = OUTPUT_DIR / f"{table}.csv"
    count = 0

    with output_path.open("w", newline="", encoding="utf-8-sig") as output_file:
        writer = csv.writer(output_file)
        writer.writerow(columns)
        while rows := cursor.fetchmany(10_000):
            writer.writerows(rows)
            count += len(rows)

    return count


def main() -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    with sqlite3.connect(DATABASE) as connection:
        for table in TABLES:
            count = export_table(connection, table)
            print(f"{table}: {count:,} rows")


if __name__ == "__main__":
    main()
