"""Load official NAPS and NFDB files into a portable SQLite database."""

from __future__ import annotations

import csv
import sqlite3
from pathlib import Path
from typing import Iterable, Iterator


PROJECT_ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = PROJECT_ROOT / "data" / "raw"
DB_PATH = PROJECT_ROOT / "data" / "processed" / "canada_air_quality.db"
SCHEMA_PATH = PROJECT_ROOT / "sql" / "sqlite_schema.sql"
TRANSFORM_PATH = PROJECT_ROOT / "sql" / "sqlite_transformations.sql"
CHUNK_SIZE = 5_000


def clean(value: str | None) -> str | None:
    if value is None:
        return None
    value = value.strip()
    return value or None


def to_int(value: str | None) -> int | None:
    value = clean(value)
    return int(float(value)) if value is not None else None


def to_float(value: str | None) -> float | None:
    value = clean(value)
    return float(value) if value is not None else None


def chunks(rows: Iterable[tuple], size: int = CHUNK_SIZE) -> Iterator[list[tuple]]:
    batch: list[tuple] = []
    for row in rows:
        batch.append(row)
        if len(batch) == size:
            yield batch
            batch = []
    if batch:
        yield batch


def load_naps(conn: sqlite3.Connection) -> None:
    sql = """
        INSERT INTO raw_naps_hourly (
            source_file, source_year, pollutant, naps_id, observation_date,
            start_time_local, end_time_local, concentration, units, method_code
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    """

    for path in sorted(RAW_DIR.glob("naps_batch_*/data_*.csv")):
        def rows() -> Iterator[tuple]:
            with path.open("r", encoding="utf-8-sig", newline="") as handle:
                for row in csv.DictReader(handle):
                    date = clean(row.get("Date_yyyy_mm_dd"))
                    yield (
                        path.name,
                        int(date[:4]) if date else None,
                        clean(row.get("Pollutant")),
                        clean(row.get("NAPS_ID")),
                        date,
                        clean(row.get("Start_Time_Local_Standard")),
                        clean(row.get("End_Time_Local_Standard")),
                        to_float(row.get("Concentration")),
                        clean(row.get("Units")),
                        clean(row.get("Method_Code")),
                    )

        for batch in chunks(rows()):
            conn.executemany(sql, batch)
        conn.commit()
        print(f"Loaded NAPS measurements: {path.name}")


def load_stations(conn: sqlite3.Connection) -> None:
    sql = """
        INSERT INTO raw_stations (
            source_year, naps_id, station_name, city, province, timezone_utc,
            latitude, longitude, site_type, land_use, scale
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    """

    for batch_dir in sorted(RAW_DIR.glob("naps_batch_*")):
        data_path = next(batch_dir.glob("data_*.csv"))
        with data_path.open("r", encoding="utf-8-sig", newline="") as handle:
            first = next(csv.DictReader(handle))
            source_year = int(first["Date_yyyy_mm_dd"][:4])

        station_path = next(batch_dir.glob("stations_*.csv"))

        def rows() -> Iterator[tuple]:
            with station_path.open("r", encoding="utf-8-sig", newline="") as handle:
                for row in csv.DictReader(handle):
                    yield (
                        source_year,
                        clean(row.get("NAPS_ID")),
                        clean(row.get("Station_Name")),
                        clean(row.get("City")),
                        clean(row.get("Province/Territory_EN")),
                        to_int(row.get("Timezone_UTC")),
                        to_float(row.get("Latitude")),
                        to_float(row.get("Longitude")),
                        clean(row.get("Site_Type")),
                        clean(row.get("Land_Use")),
                        clean(row.get("Scale")),
                    )

        for batch in chunks(rows()):
            conn.executemany(sql, batch)
        conn.commit()
        print(f"Loaded station metadata: {station_path.name}")


def load_wildfires(conn: sqlite3.Connection) -> None:
    path = next((RAW_DIR / "nfdb_large_fires").glob("NFDB_point_*_large_fires.txt"))
    sql = """
        INSERT INTO raw_wildfires (
            nfdb_fire_id, source_agency, source_fire_id, fire_name, latitude,
            longitude, fire_year, fire_month, fire_day, report_date, size_ha,
            cause_standard, cause_source, fire_type
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    """

    def rows() -> Iterator[tuple]:
        with path.open("r", encoding="utf-8-sig", newline="") as handle:
            for row in csv.DictReader(handle):
                report_date = clean(row.get("REP_DATE"))
                yield (
                    clean(row.get("NFDBFIREID")),
                    clean(row.get("SRC_AGENCY")),
                    clean(row.get("FIRE_ID")),
                    clean(row.get("FIRENAME")),
                    to_float(row.get("LATITUDE")),
                    to_float(row.get("LONGITUDE")),
                    to_int(row.get("YEAR")),
                    to_int(row.get("MONTH")),
                    to_int(row.get("DAY")),
                    report_date[:10] if report_date else None,
                    to_float(row.get("SIZE_HA")),
                    clean(row.get("CAUSE22")),
                    clean(row.get("CCAUSE")),
                    clean(row.get("FIRE_TYPE")),
                )

    for batch in chunks(rows()):
        conn.executemany(sql, batch)
    conn.commit()
    print(f"Loaded wildfire records: {path.name}")


def print_counts(conn: sqlite3.Connection) -> None:
    for table in (
        "raw_naps_hourly",
        "dim_station",
        "fact_air_quality_station_daily",
        "fact_city_daily_pm25",
        "fact_wildfire_2022_2024",
    ):
        count = conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
        print(f"{table}: {count:,} rows")


def main() -> None:
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    with sqlite3.connect(DB_PATH) as conn:
        conn.execute("PRAGMA foreign_keys = ON")
        conn.executescript(SCHEMA_PATH.read_text(encoding="utf-8"))
        load_naps(conn)
        load_stations(conn)
        load_wildfires(conn)
        conn.executescript(TRANSFORM_PATH.read_text(encoding="utf-8"))
        print_counts(conn)
    print(f"Database created: {DB_PATH}")


if __name__ == "__main__":
    main()
