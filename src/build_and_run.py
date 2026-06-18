"""Load source data into SQLite, run the SQL portfolio, and export results."""

import json
import sqlite3
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
WAREHOUSE = ROOT / "data" / "warehouse" / "hotel_analytics.db"
RESULTS = ROOT / "results"
SQL_DIR = ROOT / "sql"


def locate_input() -> Path:
    files = sorted(RAW.glob("*.csv"))
    if not files:
        raise FileNotFoundError("No booking CSV found. Run src/generate_demo_data.py or add hotel_bookings.csv.")
    real = [path for path in files if "demo" not in path.name.lower()]
    return real[0] if real else files[0]


def validate(df: pd.DataFrame) -> None:
    required = {
        "hotel", "is_canceled", "lead_time", "arrival_date_year", "arrival_date_month",
        "arrival_date_day_of_month", "stays_in_weekend_nights", "stays_in_week_nights",
        "adults", "children", "babies", "country", "market_segment", "distribution_channel",
        "is_repeated_guest", "previous_cancellations", "deposit_type", "customer_type", "adr",
        "total_of_special_requests", "reservation_status",
    }
    missing = required - set(df.columns)
    if missing:
        raise ValueError(f"Missing required columns: {sorted(missing)}")
    if not df["is_canceled"].isin([0, 1]).all():
        raise ValueError("is_canceled must be binary")
    if (df[["lead_time", "adr", "adults", "children", "babies"]] < 0).any().any():
        raise ValueError("Booking metrics cannot be negative")


def load_staging(connection: sqlite3.Connection, source: Path) -> int:
    bookings = pd.read_csv(source)
    validate(bookings)
    bookings.insert(0, "booking_id", range(1, len(bookings) + 1))
    bookings.to_sql("stg_hotel_bookings", connection, if_exists="replace", index=False)
    return len(bookings)


def run_query(connection, path: Path) -> pd.DataFrame:
    return pd.read_sql_query(path.read_text(encoding="utf-8"), connection)


def main() -> None:
    source = locate_input()
    WAREHOUSE.parent.mkdir(parents=True, exist_ok=True)
    RESULTS.mkdir(parents=True, exist_ok=True)
    with sqlite3.connect(WAREHOUSE) as connection:
        rows = load_staging(connection, source)
        connection.executescript((SQL_DIR / "00_build_warehouse.sql").read_text(encoding="utf-8"))
        query_files = sorted(path for path in SQL_DIR.glob("*.sql") if path.name != "00_build_warehouse.sql")
        summary = {"source_file": source.name, "bookings_loaded": rows, "queries_executed": []}
        for path in query_files:
            result = run_query(connection, path)
            output = RESULTS / f"{path.stem}.csv"
            result.to_csv(output, index=False)
            summary["queries_executed"].append({"query": path.name, "rows": len(result), "output": output.name})
        quality = pd.read_csv(RESULTS / "08_data_quality_checks.csv")
        failures = int(quality["failed_rows"].sum())
        summary["quality_failures"] = failures
        (RESULTS / "run_summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
        if failures:
            raise RuntimeError(f"Data-quality checks found {failures} failed rows")
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()

