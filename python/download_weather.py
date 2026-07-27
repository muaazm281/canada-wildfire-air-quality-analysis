"""Download daily historical weather for the eight study cities."""

import csv
import json
import sqlite3
import time
import urllib.parse
import urllib.request
from pathlib import Path


PROJECT_ROOT = Path(__file__).resolve().parents[1]
DATABASE = PROJECT_ROOT / "data" / "processed" / "canada_air_quality.db"
OUTPUT_DIR = PROJECT_ROOT / "data" / "raw" / "weather_api"
OUTPUT_FILE = OUTPUT_DIR / "open_meteo_city_daily_2022_2024.csv"
API_URL = "https://archive-api.open-meteo.com/v1/archive"
DAILY_VARIABLES = [
    "temperature_2m_mean",
    "temperature_2m_max",
    "temperature_2m_min",
    "precipitation_sum",
    "wind_speed_10m_max",
]


def load_cities() -> list[tuple[str, float, float]]:
    query = """
        SELECT city, AVG(city_latitude), AVG(city_longitude)
        FROM fact_city_daily_pm25
        GROUP BY city
        ORDER BY city
    """
    with sqlite3.connect(DATABASE) as connection:
        cities = []
        for city, latitude, longitude in connection.execute(query):
            if city.startswith("MONTR") and city.endswith("AL"):
                city = "MONTRÉAL"
            cities.append((city, round(latitude, 6), round(longitude, 6)))
        return cities


def fetch_city(city: str, latitude: float, longitude: float) -> dict:
    parameters = {
        "latitude": latitude,
        "longitude": longitude,
        "start_date": "2022-01-01",
        "end_date": "2024-12-31",
        "daily": ",".join(DAILY_VARIABLES),
        "temperature_unit": "celsius",
        "wind_speed_unit": "kmh",
        "precipitation_unit": "mm",
        "timezone": "auto",
        "models": "era5",
    }
    request_url = f"{API_URL}?{urllib.parse.urlencode(parameters)}"

    for attempt in range(3):
        try:
            with urllib.request.urlopen(request_url, timeout=60) as response:
                return json.load(response)
        except Exception:
            if attempt == 2:
                raise
            time.sleep(2 ** attempt)

    raise RuntimeError(f"Unable to download weather for {city}")


def main() -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    columns = [
        "city",
        "weather_date",
        "latitude",
        "longitude",
        "timezone",
        *DAILY_VARIABLES,
        "source",
    ]
    row_count = 0

    with OUTPUT_FILE.open("w", newline="", encoding="utf-8-sig") as output:
        writer = csv.DictWriter(output, fieldnames=columns)
        writer.writeheader()

        for city, latitude, longitude in load_cities():
            payload = fetch_city(city, latitude, longitude)
            daily = payload["daily"]
            dates = daily["time"]

            for index, weather_date in enumerate(dates):
                writer.writerow(
                    {
                        "city": city,
                        "weather_date": weather_date,
                        "latitude": payload["latitude"],
                        "longitude": payload["longitude"],
                        "timezone": payload["timezone"],
                        **{
                            variable: daily[variable][index]
                            for variable in DAILY_VARIABLES
                        },
                        "source": "Open-Meteo Historical Weather API (ERA5)",
                    }
                )
                row_count += 1

            print(f"{city}: {len(dates):,} days")

    print(f"Saved {row_count:,} rows to {OUTPUT_FILE}")


if __name__ == "__main__":
    main()
